#!/usr/bin/env python3
"""Show how agents find each skill: draw docs/skill-map.svg, and report the skills that are lost or hard to find.

Usage: skill-map.py [plugin root]
         Draw the map, then print the report.
       skill-map.py --check [plugin root]
         Change nothing. Print what is wrong, or nothing. A plugin without a map passes.
       skill-map.py --ways SKILL [plugin root]
         Print each way to one skill, with the file and line of each name on it, and the lines that say its
         name in a form that sends no agent there.
The plugin root defaults to the current directory.

A skill names another one where a Markdown file in its folder says [[skill:<name>]] or <plugin>:<name>. An agent
starts with the listed skills and the ones that session-context.md names. From there, the distance of a skill is
the number of files that the agent opens before it reads the skill's name: a SKILL.md, and one more when the
name stands only in another file of that skill. The report puts a skill that is not near in one of these:
  lost          nothing leads to it, neither from the start nor from a command that the user starts
  needs you     an agent gets there only once the user starts a command
  hard to find  the agent opens two files or more, and only one skill that it can reach names it

Exits 1 when a skill is lost, when a name fits no skill of the plugin, or when --check finds the map out of date.
The map holds a digest of the names and of this script, which --check compares, because the last digit of a
position may differ between computers.

In Python, because Bash has no floating point for the layout. Needs only the standard library. Reads no
environment variables.
"""
import difflib
import hashlib
import json
import math
import re
import subprocess
import sys
from collections import defaultdict
from html import escape
from pathlib import Path

WIDTH, HEIGHT = 1200, 1240
AGENT, YOU = "agent", "you"
CENTER = {AGENT: (570, 590), YOU: (985, 1040)}
COLORS = ["#7cc4ff", "#5eead4", "#c4b5fd", "#fda4af", "#fcd34d", "#86efac", "#f9a8d4", "#fdba74", "#a5b4fc", "#67e8f9"]
LIGHT, WARN, LOST = "#ffe2a8", "#ffb020", "#ff5d5d"


class Skills:
    """The skills of a plugin, where each one is named, and how far each one is from the start."""

    def __init__(self, root):
        self.root = root
        self.plugin = json.loads((root / ".claude-plugin/plugin.json").read_text(encoding="utf-8"))["name"]
        listing = subprocess.run([root / "scripts/skills.sh"], stdout=subprocess.PIPE, universal_newlines=True)
        if listing.returncode:
            sys.exit(1)
        self.kind = {}
        for line in sorted(listing.stdout.splitlines()):
            name, visibility, command, _ = line.split("\t")
            self.kind[name] = "listed" if visibility == "listed" else "command" if command == "command" else "hidden"
        self.names = defaultdict(list)  # (the skill that names, the named one) -> (file, line number, line)
        self.unknown = []
        self.files = {AGENT: [root / "session-context.md"] if (root / "session-context.md").exists() else []}
        for name in self.kind:
            self.files[name] = sorted((root / "skills" / name).rglob("*.md"))
        form = re.compile(r"(?:\[\[skill|\b%s):([a-z0-9-]+)" % re.escape(self.plugin))
        for source, files in self.files.items():
            for file in files:
                for number, line in enumerate(file.read_text(encoding="utf-8").splitlines(), 1):
                    for target in form.findall(line):
                        place = (file.relative_to(root).as_posix(), number, line.strip())
                        if target not in self.kind:
                            self.unknown.append((target, place))
                        elif target != source:
                            self.names[source, target].append(place)
        self.measure()

    def cost(self, source, target):
        """The files of source that an agent opens before it reads the name of target."""
        return 1 if any(place[0].endswith("/SKILL.md") for place in self.names[source, target]) else 2

    def measure(self):
        self.distance, self.parent, self.start = {}, {}, {}
        first = [n for n in self.kind if self.kind[n] == "listed" or (AGENT, n) in self.names]
        self.spread(first, AGENT)
        rest = [n for n in self.kind if n not in self.distance and self.kind[n] == "command"]
        self.spread([n for n in rest if not any((other, n) in self.names for other in rest)], YOU)
        for name in rest:  # commands that only name each other
            if name not in self.distance:
                self.spread([name], YOU)
        self.lost = [n for n in self.kind if n not in self.distance]
        self.by_you = sorted((n for n in self.kind if self.start.get(n) == YOU), key=self.way)
        self.hard = [n for n in self.kind if self.start.get(n) == AGENT and self.distance[n] >= 2
                     and len(self.sources(n, AGENT)) == 1]
        self.hard.sort(key=lambda n: (-self.distance[n], n))

    def spread(self, first, start):
        """Give each skill that first leads to its distance, nearest first, and the skill that the way comes from."""
        for name in first:
            self.distance[name], self.parent[name], self.start[name] = 0, start, start
        while True:
            best = None
            for source, target in self.names:
                if self.start.get(source) != start or target in self.distance:
                    continue
                length = self.distance[source] + self.cost(source, target)
                candidate = (length, -len(self.names[source, target]), source, target)
                if best is None or candidate < best:
                    best = candidate
            if best is None:
                return
            self.distance[best[3]], self.parent[best[3]], self.start[best[3]] = best[0], best[2], start

    def sources(self, name, start=None):
        return sorted(a for a, b in self.names if b == name and a != AGENT and (not start or self.start.get(a) == start))

    def way(self, name):
        way = [name]
        while way[0] in self.parent:
            way.insert(0, self.parent[way[0]])
        return way

    def place(self, source, target):
        """The line of source that an agent reads first."""
        return min(self.names[source, target], key=lambda p: (not p[0].endswith("/SKILL.md"), p))

    def unmarked(self, name):
        """Lines of other skills that say a skill's name as `name`, which sends no agent there."""
        found = []
        for source, files in self.files.items():
            for file in files if source != name else []:
                for number, line in enumerate(file.read_text(encoding="utf-8").splitlines(), 1):
                    if "`%s`" % name in line:
                        found.append((file.relative_to(self.root).as_posix(), number, line.strip()))
        return found

    def digest(self):
        graph = [sorted(self.kind.items()), sorted((a, b, self.cost(a, b)) for a, b in self.names), self.lost]
        return hashlib.sha256(json.dumps(graph).encode() + Path(__file__).read_bytes()).hexdigest()[:16]


def count(number, word):
    return "%d %s%s" % (number, word, "" if number == 1 else "s")


def show(place, name, indent="    "):
    """One line: where a name stands, and the words around it."""
    text = place[2]
    middle = max(text.find(":" + name), text.find("`" + name), 0)
    low = max(0, min(middle - 70, len(text) - 150))
    return "%s%s:%d: %s%s%s" % (indent, place[0], place[1], "..." * (low > 0), text[low:low + 150], "..." * (low + 150 < len(text)))


def problems(skills):
    """What fails the check, one block of lines each."""
    for name in skills.lost:
        yield "\n".join(["Lost: nothing leads to %s. Name it as [[skill:%s]] in the skill whose step needs it." % (name, name)]
                        + ["  Named by %s, which is lost too." % s for s in skills.sources(name)]
                        + [show(p, name, "  Says its name, but sends no agent there: ") for p in skills.unmarked(name)])
    for target, place in skills.unknown:
        near = difflib.get_close_matches(target, skills.kind, 1)
        yield "No such skill: %s%s\n%s" % (target, ". Did you mean %s?" % near[0] if near else "", show(place, target, "  "))


def report(skills):
    found = len([n for n in skills.kind if skills.start.get(n) == AGENT])
    print("%s: an agent finds %d by itself, %d of them hard to find. %d need you to start one, %d lost." % (
        count(len(skills.kind), "skill"), found, len(skills.hard), len(skills.by_you), len(skills.lost)))
    for block in problems(skills):
        print("\n" + block)
    if skills.hard:
        print("\nHard to find: one skill names it, and the agent opens this many files first")
        for name in skills.hard:
            print("  %d  %s\n%s" % (skills.distance[name], " > ".join(skills.way(name)[1:]),
                                    show(skills.place(skills.parent[name], name), name, "       ")))
    if skills.by_you:
        print("\nNeeds you: no agent gets there until you start the first command")
        for name in skills.by_you:
            print("  " + " > ".join(skills.way(name)[1:]))
    print("\nSee each way to a skill with: skill-map.py --ways SKILL")


def ways(skills, name):
    if name not in skills.kind:
        near = difflib.get_close_matches(name, skills.kind, 1)
        sys.exit("skill-map: no skill named %s%s" % (name, ", did you mean %s?" % near[0] if near else ""))
    if name in skills.lost:
        print("%s (%s) is lost: nothing leads to it." % (name, skills.kind[name]))
    else:
        way = skills.way(name)
        who = "An agent opens %s first" % count(skills.distance[name], "file") if way[0] == AGENT else "Only once you start %s" % way[1]
        print("%s (%s). %s.\n\nShortest way: %s" % (name, skills.kind[name], who, " > ".join(way)))
        for source, target in zip(way, way[1:]):
            if (source, target) in skills.names:
                print(show(skills.place(source, target), target))
            elif source == AGENT:
                print("    %s is listed, so its description is in view" % target)
    print("\nNamed in:")
    for source in ([AGENT] if (AGENT, name) in skills.names else []) + skills.sources(name):
        state = "" if source == AGENT or skills.start.get(source) == AGENT else \
            "  (needs you)" if source in skills.start else "  (lost)"
        print("  %s%s" % ("the session context" if source == AGENT else source, state))
        for place in skills.names[source, name]:
            print(show(place, name))
    unmarked = skills.unmarked(name)
    if unmarked:
        print("\nSaid without [[skill:%s]], so no agent is sent there:" % name)
        for place in unmarked:
            print(show(place, name))


class Map:
    """A drawing in which skills grow away from the agent, and each name is an arrow."""

    def __init__(self, skills):
        self.skills = skills
        self.nodes = [AGENT, YOU] + list(skills.kind)
        self.children = defaultdict(list)
        for name, parent in skills.parent.items():
            self.children[parent].append(name)
        self.radius = {n: 6 + 2 * math.sqrt(len(skills.sources(n))) + 3 * (skills.kind[n] == "listed") for n in skills.kind}
        self.radius[AGENT] = self.radius[YOU] = 15
        self.color = {AGENT: LIGHT, YOU: LIGHT}
        for start in (AGENT, YOU):
            for i, name in enumerate(self.children[start]):
                self.paint(name, COLORS[i % len(COLORS)])
        for name in skills.lost:
            self.color[name] = LOST
        self.arrange()

    def paint(self, name, color):
        self.color[name] = color
        for child in self.children[name]:
            self.paint(child, color)

    def leaves(self, name):
        return sum(self.leaves(c) for c in self.children[name]) or 1

    def box(self, name):
        """Half the width of a node with its label, and how far it reaches up and down."""
        return max(len(name) * 3.55 + 7, self.radius[name] + 5), self.radius[name] + 6, self.radius[name] + 24

    def grow(self, name, start, low, high, depth):
        """Place a branch: each skill in the middle of its share of the circle, further out at each step."""
        x, y = CENTER[start]
        ring = [0, 165, 315, 430, 520, 600][min(depth, 5)] * (1 if start == AGENT else 0.85)
        middle = (low + high) / 2
        self.at[name] = [x + ring * 1.08 * math.cos(middle), y + ring * math.sin(middle)]
        self.ring[name] = ring
        total = self.leaves(name)
        for child in self.children[name]:
            share = (high - low) * self.leaves(child) / total
            self.grow(child, start, low, low + share, depth + 1)
            low += share

    def arrange(self):
        self.at, self.ring = {}, {}
        self.grow(AGENT, AGENT, -2.0, -2.0 + 2 * math.pi, 0)
        self.grow(YOU, YOU, -2.2, -2.2 + 2 * math.pi, 0)
        for i, name in enumerate(self.skills.lost):
            self.at[name], self.ring[name] = [WIDTH - 110 - 150 * (i % 3), 130 + 60 * (i // 3)], None
        for step in range(500):
            heat = 1 - step / 500
            for name, parent in self.skills.parent.items():  # a branch pulls its two ends together
                a, b = self.at[parent], self.at[name]
                dx, dy = b[0] - a[0], b[1] - a[1]
                far = math.hypot(dx, dy) or 1
                pull = (far - (110 + 4 * self.leaves(name))) / far * 0.04 * heat
                if parent not in CENTER:
                    a[0] += dx * pull
                    a[1] += dy * pull
                b[0] -= dx * pull
                b[1] -= dy * pull
            for name, start in self.skills.start.items():  # and each skill keeps near its ring
                x, y = CENTER[start]
                p = self.at[name]
                dx, dy = (p[0] - x) / 1.08, p[1] - y
                far = math.hypot(dx, dy) or 1
                push = (self.ring[name] - far) / far * 0.05
                p[0] += dx * push
                p[1] += dy * push
            for i, one in enumerate(self.nodes):  # no two labels touch
                for two in self.nodes[i + 1:]:
                    a, b = self.at[one], self.at[two]
                    (wide1, up1, down1), (wide2, up2, down2) = self.box(one), self.box(two)
                    dx, dy = b[0] - a[0], b[1] - a[1]
                    over_x = wide1 + wide2 + 8 - abs(dx)
                    over_y = (down1 + up2 if dy > 0 else down2 + up1) + 8 - abs(dy)
                    if over_x <= 0 or over_y <= 0:
                        continue
                    move = [0, math.copysign(over_y, dy)] if over_y < over_x else [math.copysign(over_x, dx), 0]
                    fixed = (one in CENTER) + (two in CENTER)
                    for p, held, sign in ((a, one in CENTER, -1), (b, two in CENTER, 1)):
                        if not held:
                            share = 0.5 if not fixed else 1
                            p[0] += sign * move[0] * share * 0.6
                            p[1] += sign * move[1] * share * 0.6
            for name in self.nodes:
                if name not in CENTER:
                    wide, up, down = self.box(name)
                    p = self.at[name]
                    p[0] = min(max(p[0], wide + 18), WIDTH - wide - 18)
                    p[1] = min(max(p[1], 110 + up), HEIGHT - down - 18)
                    if p[1] + down > HEIGHT - 232:  # the legend's corner
                        p[0] = max(p[0], 330 + wide)

    def curve(self, source, target, bend):
        """A curve from the edge of one node to the edge of another, as four points."""
        (x1, y1), (x2, y2) = self.at[source], self.at[target]
        dx, dy = x2 - x1, y2 - y1
        far = math.hypot(dx, dy) or 1
        nx, ny = -dy / far, dx / far
        one = (x1 + dx * 0.35 + nx * bend * far, y1 + dy * 0.35 + ny * bend * far)
        two = (x1 + dx * 0.7 + nx * bend * far, y1 + dy * 0.7 + ny * bend * far)
        ends = []
        for (x, y), (cx, cy), name, gap in (((x1, y1), one, source, 0), ((x2, y2), two, target, 4)):
            reach = math.hypot(cx - x, cy - y) or 1
            size = self.radius[name] + gap
            ends.append((x + (cx - x) / reach * size, y + (cy - y) / reach * size))
        return ends[0], one, two, ends[1]

    @staticmethod
    def head(points, size):
        """An arrowhead at the end of a curve, and the point where the line stops under it."""
        (cx, cy), (x, y) = points[2], points[3]
        far = math.hypot(x - cx, y - cy) or 1
        dx, dy = (x - cx) / far * size, (y - cy) / far * size
        back = (x - dx, y - dy)
        return "M%.1f %.1fL%.1f %.1fL%.1f %.1fZ" % (
            x, y, back[0] - dy * 0.5, back[1] + dx * 0.5, back[0] + dy * 0.5, back[1] - dx * 0.5), back

    def branch(self, source, target):
        """The shortest way: a branch that gets thinner as it grows, with an arrowhead."""
        bend = 0.13 if int(hashlib.md5(target.encode()).hexdigest(), 16) % 2 else -0.13
        points = list(self.curve(source, target, bend))
        head, points[3] = self.head(points, 11)
        thick, thin = 2.2 + 1.5 * math.sqrt(self.leaves(target)), 1.6
        left, right = [], []
        for i in range(11):
            t = i / 10
            a, b, c, d = (1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3
            x, y = (sum(k * p[j] for k, p in zip((a, b, c, d), points)) for j in (0, 1))
            a, b, c = (1 - t) ** 2, 2 * t * (1 - t), t * t
            sx, sy = (sum(k * (q[j] - p[j]) for k, p, q in zip((a, b, c), points, points[1:])) for j in (0, 1))
            far = math.hypot(sx, sy) or 1
            half = (thick + (thin - thick) * t) / 2
            left.append("%.1f %.1f" % (x - sy / far * half, y + sx / far * half))
            right.append("%.1f %.1f" % (x + sy / far * half, y - sx / far * half))
        return '<path d="M%sZ%s"/>' % ("L".join(left + right[::-1]), head)

    def link(self, source, target):
        """Any other name: a thin line with an arrowhead, dashed when it stands only in a reference file."""
        points = list(self.curve(source, target, 0.16))
        head, points[3] = self.head(points, 7)
        dash = ' stroke-dasharray="2 4"' if self.skills.cost(source, target) == 2 else ""
        return '<path d="M%.1f %.1fC%.1f %.1f %.1f %.1f %.1f %.1f" fill="none" stroke="%s"%s/><path d="%s"/>' % (
            *points[0], *points[1], *points[2], *points[3], self.color[source], dash, head)

    def node(self, name):
        skills = self.skills
        (x, y), r, color = self.at[name], self.radius[name], self.color[name]
        kind = skills.kind.get(name, "start")
        tone = LOST if name in skills.lost else WARN if name in skills.hard else None
        out = ['<g id="n-%s" class="n" transform="translate(%.1f %.1f)">' % (name, x, y)]
        if kind != "start":
            into, onto = skills.sources(name), sorted(b for a, b in skills.names if a == name)
            how = "lost: nothing leads to it" if name in skills.lost else "only once you start %s" % skills.way(name)[1] \
                if name in skills.by_you else "an agent opens %s first" % count(skills.distance[name], "file")
            out.append("<title>%s (%s), %s\nnamed by: %s\nnames: %s</title>" % (
                name, kind, how, ", ".join(into) or "no skill", ", ".join(onto) or "no skill"))
        if kind in ("listed", "start"):
            out.append('<circle r="%.1f" fill="%s" opacity=".18"/><circle r="%.1f" fill="%s"/>' % (r * 1.8, color, r, color))
        elif kind == "command":
            out.append('<circle r="%.1f" fill="#0d1428" stroke="%s" stroke-width="2.4"/>' % (r, color))
        else:
            out.append('<circle r="%.1f" fill="%s" fill-opacity=".5"/>' % (r, color))
        if tone:
            out.append('<circle r="%.1f" fill="none" stroke="%s" stroke-width="1.8" stroke-dasharray="3 3"/>' % (r + 5, tone))
        out.append('<text y="%.1f"%s%s>%s</text></g>' % (
            r + 17, ' class="%s"' % kind if kind in ("listed", "start") else "", ' style="fill:%s"' % tone if tone else "", escape(name)))
        return "".join(out)

    def legend(self):
        rows = [
            ('<circle cx="14" r="8" fill="%s"/>' % LIGHT, "listed: its description is in view"),
            ('<circle cx="14" r="7" fill="#0d1428" stroke="%s" stroke-width="2.4"/>' % LIGHT, "command: you can start it too"),
            ('<circle cx="14" r="8" fill="%s" fill-opacity=".5"/>' % LIGHT, "hidden: needs a skill that names it"),
            ('<path d="M0 -3L20 -1V-5L29 0L20 5V1L0 3Z" fill="%s"/>' % LIGHT, "the shortest way"),
            ('<path d="M0 0H22" stroke="%s"/><path d="M29 0L22 -3.5V3.5Z" fill="%s"/>' % (LIGHT, LIGHT), "another skill that names it"),
            ('<path d="M0 0H22" stroke="%s" stroke-dasharray="2 4"/><path d="M29 0L22 -3.5V3.5Z" fill="%s"/>' % (LIGHT, LIGHT),
             "the same, in a reference file"),
            ('<circle cx="14" r="8" fill="none" stroke="%s" stroke-width="1.8" stroke-dasharray="3 3"/>' % WARN, "hard to find: one way, two files or more"),
            ('<circle cx="14" r="8" fill="none" stroke="%s" stroke-width="1.8" stroke-dasharray="3 3"/>' % LOST, "lost: nothing leads to it"),
        ]
        return "".join('<g transform="translate(36 %d)">%s<text x="42" y="4.5" class="key">%s</text></g>' % (
            HEIGHT - 212 + 24 * i, mark, words) for i, (mark, words) in enumerate(rows))

    def draw(self):
        skills = self.skills
        ties = set(skills.parent.items())
        links = "".join('<g class="l f-%s t-%s" fill="%s">%s</g>\n' % (a, b, self.color[a], self.link(a, b))
                        for a, b in sorted(skills.names) if a != AGENT and (b, a) not in ties)
        branches = "".join('<g class="b f-%s t-%s" fill="%s">%s</g>\n' % (
            p, n, LIGHT if p in CENTER else self.color[n], self.branch(p, n)) for n, p in sorted(skills.parent.items()))
        rules = "".join("svg:has(#n-%s:hover) :is(.f-%s,.t-%s){opacity:1}" % (n, n, n) for n in self.nodes)
        found = len(skills.kind) - len(skills.by_you) - len(skills.lost)
        glow = "".join('<circle cx="%d" cy="%d" r="%d" fill="url(#light)"/>' % (*CENTER[s], r) for s, r in ((AGENT, 640), (YOU, 260)))
        return """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-labelledby="title">
<!-- Generated by scripts/skill-map.py. Run it again instead of editing this file. digest: {digest} -->
<title id="title">How an agent finds each skill: arrows lead from the agent, and from each skill to the ones it names</title>
<defs>
<radialGradient id="light"><stop stop-color="{light}" stop-opacity=".30"/><stop offset=".3" stop-color="#8fa6e8" stop-opacity=".14"/><stop offset="1" stop-color="#8fa6e8" stop-opacity="0"/></radialGradient>
<clipPath id="card"><rect width="{w}" height="{h}" rx="24"/></clipPath>
</defs>
<style>
text{{font:13px ui-sans-serif,system-ui,-apple-system,"Segoe UI",Helvetica,Arial,sans-serif;fill:#dfe6f7;text-anchor:middle;paint-order:stroke;stroke:#0b1122;stroke-width:4px;stroke-linejoin:round}}
.listed{{font-weight:700;fill:#fff}}.start{{font-weight:700;font-size:15px;fill:{light}}}
.big{{font-size:28px;font-weight:700;text-anchor:start;fill:#fff}}.key{{text-anchor:start;fill:#a9b4d0}}
.l{{opacity:.3}}.b{{opacity:.85}}.l,.b{{transition:opacity .15s}}.n{{cursor:default}}
svg:has(.n:hover) :is(.l,.b){{opacity:.05}}{rules}
</style>
<g clip-path="url(#card)">
<rect width="{w}" height="{h}" fill="#0b1122"/>{glow}
<text x="36" y="56" class="big">How an agent finds each skill</text>
<text x="36" y="82" class="key">{total} skills: an agent finds {found} by itself, {hard} of them hard to find. {you} need you to start one, {lost} lost.</text>
{links}{branches}{nodes}
{legend}
</g>
</svg>
""".format(w=WIDTH, h=HEIGHT, digest=skills.digest(), light=LIGHT, rules=rules, glow=glow, total=len(skills.kind), found=found,
           hard=len(skills.hard), you=len(skills.by_you), lost=len(skills.lost), links=links, branches=branches,
           nodes="\n".join(self.node(n) for n in self.nodes), legend=self.legend())


def main(arguments):
    mode, skill = "draw", None
    if arguments[:1] == ["--check"]:
        mode, arguments = "check", arguments[1:]
    elif arguments[:1] == ["--ways"] and len(arguments) > 1:
        mode, skill, arguments = "ways", arguments[1], arguments[2:]
    if len(arguments) > 1 or any(a.startswith("-") for a in arguments):
        sys.exit("usage: skill-map.py [--check | --ways SKILL] [plugin root]")
    root = Path(arguments[0] if arguments else ".").resolve()
    file = root / "docs/skill-map.svg"
    if mode == "check" and not file.exists():
        return 0
    skills = Skills(root)
    if mode == "ways":
        ways(skills, skill)
        return 0
    wrong = list(problems(skills))
    if mode == "check":
        if "digest: %s " % skills.digest() not in file.read_text(encoding="utf-8"):
            wrong.append("docs/skill-map.svg: out of date; run scripts/skill-map.py and commit it")
        if wrong:
            print("\n".join(wrong))
        return 1 if wrong else 0
    file.parent.mkdir(exist_ok=True)
    file.write_text(Map(skills).draw(), encoding="utf-8")
    report(skills)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
