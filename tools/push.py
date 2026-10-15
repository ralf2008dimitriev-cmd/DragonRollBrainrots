#!/usr/bin/env python3
"""Push src/ files into the open Studio place via the robloxstudio MCP server.
Path mapping: src/<Service>/<A>/<B>.server.lua -> game.<Service>.A.B (Script)
.client.lua -> LocalScript, .lua -> ModuleScript, *.luau run-once edit scripts are not pushed.
Usage: push.py [file ...]  (default: all files under src)"""
import json, sys, pathlib, urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent / "src"
URL = "http://localhost:58741/mcp"

def call(tool, args):
    body = json.dumps({"jsonrpc": "2.0", "id": 1, "method": "tools/call",
                       "params": {"name": tool, "arguments": args}}).encode()
    req = urllib.request.Request(URL, body, {"Content-Type": "application/json",
                                             "Accept": "application/json, text/event-stream"})
    raw = urllib.request.urlopen(req, timeout=60).read().decode()
    data = [l[5:] for l in raw.splitlines() if l.startswith("data:")]
    return json.loads(data[-1] if data else raw)

def luau(code, target="edit"):
    r = call("execute_luau", {"code": code, "target": target})
    txt = r.get("result", {}).get("content", [{}])[0].get("text", "") if "result" in r else json.dumps(r)
    return txt

def push(f):
    rel = f.relative_to(ROOT)
    name = rel.name
    cls = "Script" if name.endswith(".server.lua") else "LocalScript" if name.endswith(".client.lua") else "ModuleScript"
    base = name.split(".")[0]
    parts = list(rel.parts[:-1]) + [base]
    src = f.read_text()
    assert "]=====]" not in src
    code = f"""
local parts = {json.dumps(parts)}
local parent = game:GetService(parts[1])
for i = 2, #parts - 1 do
  local c = parent:FindFirstChild(parts[i])
  if not c then c = Instance.new("Folder"); c.Name = parts[i]; c.Parent = parent end
  parent = c
end
local s = parent:FindFirstChild(parts[#parts])
if s and s.ClassName ~= "{cls}" then s:Destroy(); s = nil end
if not s then s = Instance.new("{cls}"); s.Name = parts[#parts]; s.Parent = parent end
s.Source = [=====[{src}]=====]
return s:GetFullName()
""".replace("local parts = [", "local parts = {").replace('"]\nlocal parent', '"}\nlocal parent')
    print(rel, "->", luau(code)[:200])

if __name__ == "__main__":
    files = [pathlib.Path(a).resolve() for a in sys.argv[1:]] or sorted(p for p in ROOT.rglob("*.lua"))
    for f in files:
        if f.suffix == ".luau":  # one-off edit-mode build script
            print(f.name, "->", luau(f.read_text())[:1500])
        else:
            push(f)
