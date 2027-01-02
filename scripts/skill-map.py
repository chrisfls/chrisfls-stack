#!/usr/bin/env python3
"""Show how agents find each skill: draw it twice in docs/, and report the skills that are lost or hard to find.

Usage: skill-map.py [plugin root]
         Draw docs/skill-paths.svg, the shortest way to each skill, and docs/skill-map.svg, a graph of every name.
         Then print the report.
       skill-map.py --check [plugin root]
         Change nothing. Print what is wrong, or nothing. A plugin without a map passes.
       skill-map.py --ways SKILL [plugin root]
         Print the shortest way to one skill, each skill that names it, with the files and lines, and the lines
         that say its name in a form that sends no agent there.
The plugin root defaults to the current directory.

A skill names another one where a Markdown file in its folder says [[skill:<name>]] or <plugin>:<name>. An agent
starts with the listed skills and the ones that session-context.md names, in every session. The text that
setup-instructions.sh writes for the recommended settings adds more, for a user who took them. From there, the distance of a skill is the
number of files that the agent opens before it reads the skill's name: a SKILL.md, and one more when the name
stands only in another file of that skill. The report puts a skill that is not near in one of these:
  lost          nothing leads to it, neither from the start nor from a command that the user starts
  needs you     an agent gets there only once the user starts a command
  hard to find  the agent opens two files or more, and only one skill that it can reach names it

Exits 1 when a skill is lost, when a name fits no skill of the plugin, or when --check finds a drawing out of date.
The drawings also say what the skills in view cost, with the two token figures of README.md, if it has them.
Each drawing holds a digest of the names, these figures and this script, which --check compares, because the last digit of a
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

WIDTH, HEIGHT = 1200, 1160
AGENT, SETUP, YOU = "agent", "setup", "you"
COLORS = ["#7cc4ff", "#5eead4", "#c4b5fd", "#fda4af", "#fcd34d", "#86efac", "#f9a8d4", "#fdba74", "#a5b4fc", "#67e8f9"]
LIGHT, PLAIN, WARN, LOST = "#ffe2a8", "#aab4cc", "#ffb020", "#ff5d5d"
GROUND = "#1b1b22"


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
        self.texts = self.opening()  # a source -> (file, its lines)
        for name in self.kind:
            self.texts[name] = [(file.relative_to(root).as_posix(), file.read_text(encoding="utf-8").splitlines())
                                for file in sorted((root / "skills" / name).rglob("*.md"))]
        # A name that sends an agent to a skill, and anything in double brackets that looks like a try at one.
        form = re.compile(r"\[\[(skill):([a-z0-9-]+)\]\]|\[\[\s*(\w+)\s*:([^\]<]+)\]\]|\b%s:()([a-z0-9-]+)" % re.escape(self.plugin))
        for source, texts in self.texts.items():
            for file, lines in texts:
                for number, line in enumerate(lines, 1):
                    for _, marked, _, bad, _, plain in form.findall(line):
                        target = marked or plain or bad
                        place = (file, number, line.strip())
                        if bad or target not in self.kind:
                            self.unknown.append((target, place))
                        elif target != source:
                            self.names[source, target].append(place)
        if self.unknown:  # a layer plugin also names the skills of the plugins under its vendor/
            below = {file.parent.name for file in root.glob("vendor/**/skills/*/SKILL.md")}
            self.unknown = [(target, place) for target, place in self.unknown
                            if target not in below or "[[skill:%s]]" % target not in place[2]]
        readme = (root / "README.md").read_text(encoding="utf-8") if (root / "README.md").exists() else ""
        self.tokens = [(re.findall(form, readme) or [""])[0] for form in (r"about ([\d,]+) input tokens", r"about ([\d,]+) tokens more")]
        self.assumed = " with the recommended setup" if SETUP in self.texts else ""
        self.measure()

    def opening(self):
        """What a session starts with, next to the descriptions of the listed skills."""
        texts = {AGENT: []}
        if (self.root / "session-context.md").exists():
            texts[AGENT].append(("session-context.md", (self.root / "session-context.md").read_text(encoding="utf-8").splitlines()))
        if (self.root / "scripts/setup-instructions.sh").exists():
            setup = subprocess.run([self.root / "scripts/setup-instructions.sh", "show", "recommended"],
                                   stdout=subprocess.PIPE, universal_newlines=True)
            if setup.returncode:
                sys.exit(1)
            # The marker lines around the text say which command wrote it, and send no agent there.
            lines = ["" if line.startswith("<!--") else line for line in setup.stdout.splitlines()]
            texts[SETUP] = [("setup-instructions.sh show recommended", lines)]
        return texts

    def cost(self, source, target):
        """The files of source that an agent opens before it reads the name of target."""
        return 1 if any(place[0].endswith("/SKILL.md") for place in self.names[source, target]) else 2

    def measure(self):
        self.distance, self.parent, self.start = {}, {}, {}
        first = {n: SETUP for n in self.kind if (SETUP, n) in self.names}
        first.update({n: AGENT for n in self.kind if self.kind[n] == "listed" or (AGENT, n) in self.names})
        self.spread(first, AGENT)
        rest = [n for n in self.kind if n not in self.distance and self.kind[n] == "command"]
        self.spread({n: YOU for n in rest if not any((other, n) in self.names for other in rest)}, YOU)
        for name in rest:  # commands that only name each other
            if name not in self.distance:
                self.spread({name: YOU}, YOU)
        self.lost = [n for n in self.kind if n not in self.distance]
        self.by_you = sorted((n for n in self.kind if self.start.get(n) == YOU), key=self.way)
        self.hard = [n for n in self.kind if self.start.get(n) == AGENT and self.distance[n] >= 2
                     and len(self.sources(n, AGENT)) == 1]
        self.hard.sort(key=lambda n: (-self.distance[n], n))

    def spread(self, first, start):
        """Give each skill that first leads to its distance, nearest first, and the one that the way comes from."""
        for name, parent in first.items():
            self.distance[name], self.parent[name], self.start[name] = 0, parent, start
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
        return sorted(a for a, b in self.names if b == name and a in self.kind and (not start or self.start.get(a) == start))

    def way(self, name):
        way = [name]
        while way[0] in self.parent:
            way.insert(0, self.parent[way[0]])
        return way

    def when(self, name):
        if name in self.lost:
            return "lost, because nothing leads to it"
        if self.start[name] == YOU:
            return "only once you start %s" % self.way(name)[1]
        return "an agent opens %s first" % count(self.distance[name], "file") if self.distance[name] else \
            "in view in every session" if self.parent[name] == AGENT else "in view with the recommended setup"

    def place(self, source, target):
        """The line of source that an agent reads first."""
        return min(self.names[source, target], key=lambda p: (not p[0].endswith("/SKILL.md"), p))

    def unmarked(self, name):
        """Lines of other skills that say a skill's name in a form that sends no agent there.

        A name of one word, such as "how", counts only in code, in bold, or after a slash.
        """
        found = []
        said = re.compile((r"(?<![\w-])%s(?![\w-])" if "-" in name else r"[`*/]%s(?![\w-])") % name)
        sent = re.compile(r"\[\[skill:%s\]\]|\b%s:%s(?![\w-])" % (name, re.escape(self.plugin), name))
        for source, texts in self.texts.items():
            for file, lines in texts if source != name else []:
                for number, line in enumerate(lines, 1):
                    if said.search(line) and not sent.search(line):
                        found.append((file, number, line.strip()))
        return found

    def digest(self):
        graph = [sorted(self.kind.items()), sorted((a, b, self.cost(a, b)) for a, b in self.names), sorted(self.parent.items()), self.tokens]
        return hashlib.sha256(json.dumps(graph).encode() + Path(__file__).read_bytes()).hexdigest()[:16]


def count(number, word):
    return "%d %s%s" % (number, word, "" if number == 1 else "s")


def show(place, name, indent="    "):
    """One line: where a name stands, and the words around it."""
    text = place[2]
    middle = max(text.find(mark + name) for mark in (":", "`", "*", "/", ""))
    low = max(0, min(middle - 70, len(text) - 150))
    return "%s%s:%d: %s%s%s" % (indent, place[0], place[1], "..." * (low > 0), text[low:low + 150], "..." * (low + 150 < len(text)))


def problems(skills):
    """What fails the check, one block of lines each."""
    for name in skills.lost:
        yield "\n".join(["Lost: nothing leads to %s. Name it as [[skill:%s]] in the skill whose step needs it." % (name, name)]
                        + ["  Named by %s, which is lost too." % s for s in skills.sources(name)]
                        + [show(p, name, "  Says its name, but sends no agent there: ") for p in skills.unmarked(name)])
    for target, place in skills.unknown:
        near = difflib.get_close_matches(target.strip().lower(), skills.kind, 1)
        yield "Broken name: %s%s\n%s" % (target, ". Did you mean [[skill:%s]]?" % near[0] if near else "", show(place, target, "  "))


def report(skills):
    found = len([n for n in skills.kind if skills.start.get(n) == AGENT])
    print("%s: an agent finds %d by itself%s, %d of them hard to find. %d need you to start one, %d lost." % (
        count(len(skills.kind), "skill"), found, skills.assumed, len(skills.hard), len(skills.by_you), len(skills.lost)))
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
    print("\nSee what leads to a skill with: skill-map.py --ways SKILL")


def ways(skills, name):
    if name not in skills.kind:
        near = difflib.get_close_matches(name, skills.kind, 1)
        sys.exit("skill-map: no skill named %s%s" % (name, ", did you mean %s?" % near[0] if near else ""))
    if name in skills.lost:
        print("%s (%s) is lost: nothing leads to it." % (name, skills.kind[name]))
    else:
        way = skills.way(name)
        print("%s (%s): %s.\n\nShortest way: %s" % (name, skills.kind[name], skills.when(name), " > ".join(way)))
        for source, target in zip(way, way[1:]):
            if (source, target) in skills.names:
                print(show(skills.place(source, target), target))
            elif source == AGENT:
                print("    %s is listed, so its description is in view" % target)
    print("\nNamed in:")
    openings = {AGENT: "the start of every session", SETUP: "the text of the recommended setup"}
    for source in [o for o in openings if (o, name) in skills.names] + skills.sources(name):
        state = "" if source in openings or skills.start.get(source) == AGENT else \
            "  (needs you)" if source in skills.start else "  (lost)"
        print("  %s%s" % (openings.get(source, source), state))
        for place in skills.names[source, name]:
            print(show(place, name))
    unmarked = skills.unmarked(name)
    if unmarked:
        print("\nSaid without [[skill:%s]], so no agent is sent there:" % name)
        for place in unmarked:
            print(show(place, name))


class Drawing:
    """What both drawings share: a color for each start that leads on to other skills, and the look of a dot."""

    def __init__(self, skills):
        self.skills = skills
        self.children = defaultdict(list)
        for name, parent in sorted(skills.parent.items()):
            self.children[parent].append(name)
        self.color = dict.fromkeys(skills.kind, PLAIN)
        self.color.update({AGENT: LIGHT, SETUP: LIGHT, YOU: LIGHT}, **dict.fromkeys(skills.lost, LOST))
        leading = [n for start in (AGENT, SETUP, YOU) for n in self.children[start] if self.children[n]]
        for i, name in enumerate(leading):
            self.paint(name, COLORS[i % len(COLORS)])

    def paint(self, name, color):
        self.color[name] = color
        for child in self.children[name]:
            self.paint(child, color)

    def dot(self, kind, r, color):
        if kind == "command":
            return '<circle r="%.1f" fill="%s" stroke="%s" stroke-width="2.4"/>' % (r, GROUND, color)
        return '<circle r="%.1f" fill="%s"%s/>' % (r, color, ' opacity=".55"' if kind == "hidden" else "")

    def view(self):
        """What is in view before an agent opens a file, and what that costs, in a sentence for each start."""
        plugin, setup = self.skills.tokens
        said = ["Every session has %d of the %d skills in view%s." % (
            len(self.children[AGENT]), len(self.skills.kind), ", for about %s tokens" % plugin if plugin else "")]
        if SETUP in self.skills.texts:
            said.append("The recommended setup, which is optional, adds %d%s." % (len(self.children[SETUP]), ", for about %s tokens more" % setup if setup else ""))
        return said

    def tip(self, name):
        skills = self.skills
        into, onto = skills.sources(name), sorted(b for a, b in skills.names if a == name)
        return "<title>%s (%s): %s\nnamed by: %s\nnames: %s</title>" % (
            name, skills.kind[name], skills.when(name), ", ".join(into) or "no skill", ", ".join(onto) or "no skill")


class Paths(Drawing):
    """The shortest way to each skill, read from left to right. A skill stands in the column of its distance."""

    WIDTH, ROW, LEFT = 960, 27, 150
    COLUMN = 196

    def text_end(self, name):
        wide = sum(5 if letter in "fijlrt-" else 11.5 if letter in "mw" else 8.1 for letter in name)
        return self.at[name][0] + 14 + wide * (1.07 if self.skills.kind[name] == "listed" else 1)

    def place(self, name, y):
        """Put a skill beside the middle of the ones it leads to, and return the next free row."""
        below = y
        for child in self.children[name]:
            below = self.place(child, below)
        ends = [self.at[child][1] for child in self.children[name]]
        self.at[name] = (self.LEFT + self.COLUMN * self.skills.distance[name], (ends[0] + ends[-1]) / 2 if ends else y)
        return max(below, y + self.ROW)

    def group(self, names, title, y, out, source=None):
        """A box of skills that lead on to no other, in reading order, with one arrow from the start to all of them."""
        rows = math.ceil(len(names) / 4)
        high = 44 + rows * self.ROW
        out.append('<rect x="%d" y="%d" width="%d" height="%d" rx="18" fill="#fff" fill-opacity=".045"/>' % (
            self.LEFT - 28, y, self.WIDTH - self.LEFT - 2, high))
        out.append('<text x="%d" y="%d" class="head">%s</text>' % (self.LEFT - 10, y + 26, title))
        for i, name in enumerate(names):
            self.at[name] = (self.LEFT + self.COLUMN * (i // rows), y + 50 + self.ROW * (i % rows))
        if source:
            self.into.append((source, self.LEFT - 31, y + high / 2, LIGHT))
        return y + high + 30

    def curve(self, x1, y1, x2, y2, color):
        bend = (x2 - 8 - x1) * .5
        return ('<path d="M%.1f %.1fC%.1f %.1f %.1f %.1f %.1f %.1f" fill="none" stroke="%s" stroke-width="1.5" opacity=".75"/>'
                '<path d="M%.1f %.1fl-8 -3.8v7.6Z" fill="%s"/>') % (
                    x1, y1, x1 + bend, y1, x2 - 8 - bend, y2, x2 - 8, y2, color, x2, y2, color)

    def draw(self):
        skills, self.at, self.into, out = self.skills, {}, [], []
        y, starts = 148, {}
        for start, alone, leading in (
                (AGENT, "In view in every session" + (": about %s tokens" % skills.tokens[0] if skills.tokens[0] else ""), "In view, and lead on"),
                (SETUP, "Also in view, only with the recommended setup" + (": about %s tokens more" % skills.tokens[1] if skills.tokens[1] else ""),
                 "In view, and lead on"),
                (YOU, "Only once you start them", "You start it")):
            top = y
            single = [n for n in self.children[start] if not self.children[n]]
            if single:
                y = self.group(single, alone, y, out, start)
            families = [n for n in self.children[start] if self.children[n]]
            if families:
                far = max(skills.distance[n] for n in skills.kind if skills.way(n)[0] == start)
                for i in range(far + 1):
                    words = [leading, "1 file to open"][i] if i < 2 else "%d files" % i
                    out.append('<text x="%d" y="%d" class="head">%s</text>' % (self.LEFT - 10 + self.COLUMN * i, y + 8, words))
                y += 36
                for name in families:
                    y = self.place(name, y) + 7
                    self.into.append((start, self.at[name][0] - 11, self.at[name][1], self.color[name]))
                y += 20
            starts[start] = (52, (top + y - 30) / 2) if single or families else None
        if skills.lost:
            y = self.group(skills.lost, "Lost: nothing leads to them", y, out)
        for start, x, end, color in self.into:
            out.append(self.curve(starts[start][0] + 14, starts[start][1], x, end, color))
        for name, parent in skills.parent.items():
            if parent in self.at:
                (x, end), color = self.at[name], self.color[name]
                out.append(self.curve(self.text_end(parent) + 5, self.at[parent][1], x - 11, end, color))
        for start, at in starts.items():
            if at:
                out.append('<g transform="translate(%d %d)">%s<text y="32" class="start">%s</text></g>' % (*at, self.dot("start", 13, LIGHT), start))
        for name, (x, end) in self.at.items():
            out.append('<g transform="translate(%d %.1f)">%s%s<text x="14" y="5" class="%s">%s</text></g>' % (
                x, end, self.tip(name), self.dot(skills.kind[name], 7, self.color[name]), skills.kind[name], escape(name)))
        for i, (kind, words) in enumerate((("listed", "its description is always in view"), ("command", "you can start it too"),
                                           ("hidden", "needs something that names it"))):
            out.append('<g transform="translate(%d %d)">%s<text x="14" y="5" class="key">%s: %s</text></g>' % (
                44 + (0, 300, 560)[i], y + 12, self.dot(kind, 7, PLAIN), kind, words))
        near = [n for n in skills.kind if skills.start.get(n) == AGENT]
        return """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-labelledby="title">
<!-- Generated by scripts/skill-map.py. Run it again instead of editing this file. digest: {digest} -->
<title id="title">The shortest way from the start of a session to each skill</title>
<style>
text{{font:14px ui-sans-serif,system-ui,-apple-system,"Segoe UI",Helvetica,Arial,sans-serif;fill:#dcdce4}}
.listed{{font-weight:700;fill:#fff}}.start{{font-weight:700;font-size:16px;fill:{light};text-anchor:middle}}
.big{{font-size:26px;font-weight:700;fill:#fff}}.key{{fill:#a5a5b2}}.head{{font-size:13px;font-weight:600;fill:#a5a5b2}}
</style>
<rect width="{w}" height="{h}" rx="20" fill="{ground}"/>
<text x="36" y="52" class="big">The shortest way to each skill</text>
<text x="36" y="80" class="key">{always} An arrow leads from a skill to one that it names.</text>
<text x="36" y="101" class="key">{setup}</text>
<text x="36" y="122" class="key">An agent finds {one} more after opening one file, and {more} after two or more. {you} wait until you start one.</text>
{out}
</svg>
""".format(w=self.WIDTH, h=round(y + 40), digest=skills.digest(), light=LIGHT, ground=GROUND, always=self.view()[0], setup=" ".join(self.view()[1:]),
           one=len([n for n in near if skills.distance[n] == 1]),
           more=len([n for n in near if skills.distance[n] > 1]), you=len(skills.by_you), out="\n".join(out))


class Map(Drawing):
    """A graph in which each name is an arrow, and the arrows alone pull the skills into place."""

    def __init__(self, skills):
        super().__init__(skills)
        self.nodes = [AGENT] + [SETUP] * (SETUP in skills.texts) + [YOU] + list(skills.kind)
        # Who names whom, with the skills that each starting point leads to.
        self.arrows = sorted({(a, b) for a, b in skills.names if a != AGENT}
                             | {(p, n) for n, p in skills.parent.items() if p in (AGENT, YOU)}
                             | ({(AGENT, SETUP)} if SETUP in skills.texts else set()))
        self.radius = {n: 5 + 2.2 * math.sqrt(len(skills.sources(n))) + 2 * (skills.kind[n] == "listed") for n in skills.kind}
        self.radius.update({AGENT: 13, SETUP: 13, YOU: 13})
        self.arrange()

    def box(self, name):
        """Half the width of a node with its label, and how far it reaches up and down."""
        return max(len(name) * 3.55 + 7, self.radius[name] + 5), self.radius[name] + 6, self.radius[name] + 24

    def arrange(self):
        """Let linked skills attract each other and all skills repel each other, until they rest."""
        degree = defaultdict(int)
        for a, b in self.arrows:
            degree[a] += 1
            degree[b] += 1
        # Start on a spiral, so that the same skills always give the same graph.
        self.at = {n: [30 * math.sqrt(i + 1) * math.cos(2.4 * i), 30 * math.sqrt(i + 1) * math.sin(2.4 * i)]
                   for i, n in enumerate(self.nodes)}
        speed = {n: [0.0, 0.0] for n in self.nodes}
        steps = 700
        for step in range(steps):
            heat = (1 - step / steps) ** 1.5
            for a, b in self.arrows:
                p, q = self.at[a], self.at[b]
                dx, dy = q[0] - p[0], q[1] - p[1]
                far = math.hypot(dx, dy) or 1
                pull = (far - 95) / far * heat / min(degree[a], degree[b])
                share = degree[a] / (degree[a] + degree[b])
                for name, part in ((b, -share), (a, 1 - share)):
                    speed[name][0] += dx * pull * part
                    speed[name][1] += dy * pull * part
            for i, one in enumerate(self.nodes):
                p = self.at[one]
                hold = 0.05 if degree[one] else 0.13  # no arrow holds a lost skill, so keep it in the picture
                speed[one][0] -= p[0] * hold * heat
                speed[one][1] -= p[1] * hold * 1.1 * heat
                for two in self.nodes[i + 1:]:
                    q = self.at[two]
                    dx, dy = q[0] - p[0], q[1] - p[1]
                    push = 900 * heat / max(dx * dx + dy * dy, 400)
                    for name, sign in ((one, -1), (two, 1)):
                        speed[name][0] += dx * push * sign
                        speed[name][1] += dy * push * sign
            for name in self.nodes:
                for j in (0, 1):
                    speed[name][j] *= 0.6
                    self.at[name][j] += speed[name][j]
            if step > steps / 2:
                self.part_labels()
        for _ in range(60):
            self.part_labels()
        self.fit()

    def part_labels(self):
        """Move apart each two skills whose labels touch."""
        for i, one in enumerate(self.nodes):
            for two in self.nodes[i + 1:]:
                p, q = self.at[one], self.at[two]
                (wide1, up1, down1), (wide2, up2, down2) = self.box(one), self.box(two)
                dx, dy = q[0] - p[0], q[1] - p[1]
                over_x = wide1 + wide2 - abs(dx)
                over_y = (down1 + up2 if dy > 0 else down2 + up1) - abs(dy)
                if over_x > 0 and over_y > 0:
                    j, move = (1, math.copysign(over_y, dy)) if over_y < over_x else (0, math.copysign(over_x, dx))
                    p[j] -= move * 0.3
                    q[j] += move * 0.3

    def fit(self):
        """Stretch the graph to fill the room under the title and above the legend."""
        self.size = []  # how far the graph reaches to the right, and down
        for j, low, high in ((0, 30, WIDTH - 30), (1, 130, HEIGHT - 130)):
            reach = [(self.box(n)[0],) * 2 if j == 0 else self.box(n)[1:] for n in self.nodes]
            least = min(self.at[n][j] - r[0] for n, r in zip(self.nodes, reach))
            most = max(self.at[n][j] + r[1] for n, r in zip(self.nodes, reach))
            scale = max(1, (high - low) / (most - least))
            for n in self.nodes:
                self.at[n][j] = low + (self.at[n][j] - least) * scale
            self.size.append(max(high, low + (most - least) * scale))

    def arrow(self, source, target):
        """A straight line from the edge of one dot to an arrowhead at the edge of another."""
        (x1, y1), (x2, y2) = self.at[source], self.at[target]
        far = math.hypot(x2 - x1, y2 - y1) or 1
        dx, dy = (x2 - x1) / far, (y2 - y1) / far
        x1, y1 = x1 + dx * self.radius[source], y1 + dy * self.radius[source]
        x2, y2 = x2 - dx * (self.radius[target] + 3), y2 - dy * (self.radius[target] + 3)
        bx, by = x2 - dx * 8, y2 - dy * 8
        dash = ' stroke-dasharray="2 4"' if source in self.skills.kind and self.skills.cost(source, target) == 2 else ""
        way = "b" if self.skills.parent.get(target) == source or target == SETUP else "l"
        return '<g class="%s f-%s t-%s" fill="%s" stroke="%s"><path d="M%.1f %.1fL%.1f %.1f"%s/><path d="M%.1f %.1fL%.1f %.1fL%.1f %.1fZ" stroke="none"/></g>' % (
            way, source, target, self.color[source], self.color[source], x1, y1, bx, by, dash,
            x2, y2, bx - dy * 3.6, by + dx * 3.6, bx + dy * 3.6, by - dx * 3.6)

    def node(self, name):
        skills = self.skills
        (x, y), r, color = self.at[name], self.radius[name], self.color[name]
        kind = skills.kind.get(name, "start")
        tone = LOST if name in skills.lost else WARN if name in skills.hard else None
        out = ['<g id="n-%s" class="n" transform="translate(%.1f %.1f)">' % (name, x, y)]
        if kind != "start":
            out.append(self.tip(name))
        out.append(self.dot(kind, r, color))
        if tone:
            out.append('<circle r="%.1f" fill="none" stroke="%s" stroke-width="1.8" stroke-dasharray="3 3"/>' % (r + 5, tone))
        out.append('<text y="%.1f"%s%s>%s</text></g>' % (
            r + 15, ' class="%s"' % kind if kind in ("listed", "start") else "", ' style="fill:%s"' % tone if tone else "", escape(name)))
        return "".join(out)

    def legend(self):
        line = '<path d="M0 0H22" stroke="%s"%s/><path d="M29 0L21 -3.6V3.6Z" fill="%s"/>'
        mark = '<circle cx="14" r="8" fill="none" stroke="%s" stroke-width="1.8" stroke-dasharray="3 3"/>'
        rows = [
            ('<circle cx="14" r="8" fill="%s"/>' % LIGHT, "listed: its description is in view"),
            ('<circle cx="14" r="7" fill="none" stroke="%s" stroke-width="2.4"/>' % LIGHT, "command: you can start it too"),
            ('<circle cx="14" r="8" fill="%s" opacity=".55"/>' % LIGHT, "hidden: needs something that names it"),
            (line % (LIGHT, "", LIGHT), "names it, on the shortest way"),
            ('<g opacity=".45">%s</g>' % (line % (LIGHT, "", LIGHT)), "names it too"),
            (line % (LIGHT, ' stroke-dasharray="2 4"', LIGHT), "names it in a reference file"),
            (mark % WARN, "hard to find: one way, two files or more"),
            (mark % LOST, "lost: nothing leads to it"),
        ]
        return "".join('<g transform="translate(%d %d)">%s<text x="42" y="4.5" class="key">%s</text></g>' % (
            40 + 390 * (i // 3), self.size[1] + 42 + 26 * (i % 3), mark, words) for i, (mark, words) in enumerate(rows))

    def draw(self):
        skills = self.skills
        rules = "".join("svg:has(#n-%s:hover) :is(.f-%s,.t-%s){opacity:1}" % (n, n, n) for n in self.nodes)
        found = len(skills.kind) - len(skills.by_you) - len(skills.lost)
        arrows = "\n".join(self.arrow(a, b) for a, b in sorted(self.arrows, key=lambda e: skills.parent.get(e[1]) == e[0]))
        return """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-labelledby="title">
<!-- Generated by scripts/skill-map.py. Run it again instead of editing this file. digest: {digest} -->
<title id="title">How an agent finds each skill: arrows lead from the agent, and from each skill to the ones it names</title>
<style>
text{{font:12.5px ui-sans-serif,system-ui,-apple-system,"Segoe UI",Helvetica,Arial,sans-serif;fill:#c9c9d3;text-anchor:middle;paint-order:stroke;stroke:#1b1b22;stroke-width:4px;stroke-linejoin:round}}
.listed{{font-weight:700;fill:#fff}}.start{{font-weight:700;font-size:15px;fill:{light}}}
.big{{font-size:28px;font-weight:700;text-anchor:start;fill:#fff}}.key{{text-anchor:start;fill:#a5a5b2}}
.l{{opacity:.28}}.b{{opacity:.8}}.l,.b{{transition:opacity .15s}}.n{{cursor:default}}
svg:has(.n:hover) :is(.l,.b){{opacity:.05}}{rules}
</style>
<rect width="{w}" height="{h}" rx="20" fill="{ground}"/>
<text x="36" y="56" class="big">How an agent finds each skill</text>
<text x="36" y="82" class="key">{total} skills: an agent finds {found} by itself{assumed}, {hard} of them hard to find. {you} need you to start one, {lost} lost.</text>
<text x="36" y="103" class="key">{view}</text>
{arrows}
{nodes}
{legend}
</svg>
""".format(w=round(self.size[0] + 30), h=round(self.size[1] + 130), digest=skills.digest(), light=LIGHT, ground=GROUND, rules=rules, total=len(skills.kind), found=found, view=" ".join(self.view()), assumed=skills.assumed,
           hard=len(skills.hard), you=len(skills.by_you), lost=len(skills.lost), arrows=arrows,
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
    drawings = {root / "docs/skill-paths.svg": Paths, root / "docs/skill-map.svg": Map}
    if mode == "check" and not any(file.exists() for file in drawings):
        return 0
    skills = Skills(root)
    if mode == "ways":
        ways(skills, skill)
        return 0
    wrong = list(problems(skills))
    if mode == "check":
        for file in drawings:
            if not file.exists() or "digest: %s " % skills.digest() not in file.read_text(encoding="utf-8"):
                wrong.append("docs/%s: out of date; run scripts/skill-map.py and commit it" % file.name)
        if wrong:
            print("\n".join(wrong))
        return 1 if wrong else 0
    (root / "docs").mkdir(exist_ok=True)
    for file, drawing in drawings.items():
        file.write_text(drawing(skills).draw(), encoding="utf-8")
    report(skills)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
