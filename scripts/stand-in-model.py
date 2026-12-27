#!/usr/bin/env python3
"""Stand in for a language model: a local server that keeps each request a harness sends, and answers it from rules.

Usage: stand-in-model.py FOLDER [RULES]
  Listens on a free port of 127.0.0.1, writes the port to FOLDER/port once it is ready, and runs until it is
  killed. It keeps the body of each request to a model as FOLDER/request-<NN>.json, in the order they came.
  RULES is a file of JSON lines. The first rule whose "when", a regular expression, is found in the text of
  the request gives the answer:
    {"when": "fix the test", "text": "Done. Want me to commit it?"}   a message, which ends the turn
    {"when": "read a.txt", "tool": "Read", "input": {"file_path": "a.txt"}}   a call of a tool
  A rule without "when" always fits. A request that no rule fits gets the message "ok".

It speaks the four APIs that the harnesses call, streamed or not:
  Claude Code   Anthropic Messages        ANTHROPIC_BASE_URL=http://127.0.0.1:<port>
  Codex         OpenAI Responses          model_providers.<id>.base_url = "http://127.0.0.1:<port>/v1"
  OpenCode      OpenAI Chat Completions   "baseURL": "http://127.0.0.1:<port>/v1"
  Antigravity   Gemini                    GOOGLE_GEMINI_BASE_URL=http://127.0.0.1:<port>
Amp calls its model from its own servers, so nothing on this machine can stand in for it.

In Python, because Bash has no HTTP server. Needs only the standard library. Reads no environment variables.
"""
import http.server
import json
import os
import re
import sys
import threading

folder = sys.argv[1]
rules = []
if len(sys.argv) > 2:
    with open(sys.argv[2], encoding="utf-8") as lines:
        rules = [json.loads(line) for line in lines if line.strip()]
lock = threading.Lock()
count = 0


def strings(value):
    """Yield every string in a request, so that a rule matches the text and not its JSON escapes."""
    if isinstance(value, str):
        yield value
    elif isinstance(value, dict):
        for item in value.values():
            yield from strings(item)
    elif isinstance(value, list):
        for item in value:
            yield from strings(item)


def answer(body):
    text = "\n".join(strings(body))
    for rule in rules:
        if re.search(rule.get("when", ""), text):
            return rule
    return {"text": "ok"}


def anthropic(body, rule, n):
    if "tool" in rule:
        block = {"type": "tool_use", "id": f"toolu_{n}", "name": rule["tool"], "input": rule.get("input", {})}
        start, stop = {**block, "input": {}}, "tool_use"
        delta = {"type": "input_json_delta", "partial_json": json.dumps(block["input"])}
    else:
        block, stop = {"type": "text", "text": rule["text"]}, "end_turn"
        start, delta = {"type": "text", "text": ""}, {"type": "text_delta", "text": rule["text"]}
    usage = {"input_tokens": 1, "output_tokens": 1}
    message = {"id": f"msg_{n}", "type": "message", "role": "assistant", "model": body.get("model", "stand-in"),
               "content": [block], "stop_reason": stop, "stop_sequence": None, "usage": usage}
    return message, [
        {"type": "message_start", "message": {**message, "content": [], "stop_reason": None}},
        {"type": "content_block_start", "index": 0, "content_block": start},
        {"type": "content_block_delta", "index": 0, "delta": delta},
        {"type": "content_block_stop", "index": 0},
        {"type": "message_delta", "delta": {"stop_reason": stop, "stop_sequence": None}, "usage": usage},
        {"type": "message_stop"}]


def responses(body, rule, n):
    if "tool" in rule:
        item = {"type": "function_call", "id": f"fc_{n}", "call_id": f"call_{n}", "name": rule["tool"],
                "arguments": json.dumps(rule.get("input", {}))}
    else:
        item = {"type": "message", "id": f"msg_{n}", "role": "assistant",
                "content": [{"type": "output_text", "text": rule["text"], "annotations": []}]}
    response = {"id": f"resp_{n}", "object": "response", "status": "completed", "output": [item],
                "usage": {"input_tokens": 1, "output_tokens": 1, "total_tokens": 2}}
    return response, [
        {"type": "response.created", "response": {"id": f"resp_{n}"}},
        {"type": "response.output_item.done", "output_index": 0, "item": item},
        {"type": "response.completed", "response": response}]


def chat(body, rule, n):
    message, finish = {"role": "assistant", "content": rule.get("text")}, "stop"
    if "tool" in rule:
        call = {"id": f"call_{n}", "type": "function",
                "function": {"name": rule["tool"], "arguments": json.dumps(rule.get("input", {}))}}
        message, finish = {"role": "assistant", "content": None, "tool_calls": [{"index": 0, **call}]}, "tool_calls"
    base = {"id": f"chat_{n}", "created": 0, "model": body.get("model", "stand-in")}
    usage = {"prompt_tokens": 1, "completion_tokens": 1, "total_tokens": 2}
    return {**base, "object": "chat.completion", "usage": usage,
            "choices": [{"index": 0, "message": message, "finish_reason": finish}]}, [
        {**base, "object": "chat.completion.chunk", "choices": [{"index": 0, "delta": message, "finish_reason": None}]},
        {**base, "object": "chat.completion.chunk", "usage": usage,
         "choices": [{"index": 0, "delta": {}, "finish_reason": finish}]}]


def gemini(body, rule, n):
    part = {"text": rule.get("text")}
    if "tool" in rule:
        part = {"functionCall": {"id": f"call_{n}", "name": rule["tool"], "args": rule.get("input", {})}}
    reply = {"candidates": [{"index": 0, "content": {"role": "model", "parts": [part]}, "finishReason": "STOP"}],
             "usageMetadata": {"promptTokenCount": 1, "candidatesTokenCount": 1, "totalTokenCount": 2}}
    return reply, [reply]


APIS = [(r"/messages$", anthropic), (r"/responses$", responses), (r"/chat/completions$", chat),
        (r":(stream)?[gG]enerateContent$", gemini)]


class Handler(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        global count
        raw = self.rfile.read(int(self.headers.get("content-length", 0)))
        path = self.path.split("?")[0]
        api = next((call for pattern, call in APIS if re.search(pattern, path)), None)
        if api is None:
            # Such as Anthropic's count_tokens. A harness goes on without these.
            self.reply(404, "application/json", b'{"error": {"message": "not a model request"}}')
            return
        body = json.loads(raw)
        with lock:
            count += 1
            n = count
        with open(os.path.join(folder, f"request-{n:02}.json"), "wb") as kept:
            kept.write(raw)
        whole, events = api(body, answer(body), n)
        if not (body.get("stream") or "stream" in path):
            self.reply(200, "application/json", json.dumps(whole).encode())
            return
        out = ""
        for event in events:
            out += (f"event: {event['type']}\n" if "type" in event else "") + f"data: {json.dumps(event)}\n\n"
        self.reply(200, "text/event-stream", (out + ("data: [DONE]\n\n" if api is chat else "")).encode())

    def do_GET(self):
        self.reply(404, "application/json", b"{}")

    def reply(self, status, kind, content):
        self.send_response(status)
        self.send_header("content-type", kind)
        self.send_header("content-length", str(len(content)))
        self.end_headers()
        self.wfile.write(content)

    def log_message(self, *_):
        pass


server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Handler)
with open(os.path.join(folder, "port.new"), "w", encoding="utf-8") as port:
    port.write(str(server.server_port))
os.rename(os.path.join(folder, "port.new"), os.path.join(folder, "port"))
server.serve_forever()
