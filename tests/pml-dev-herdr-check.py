#!/usr/bin/env python3
"""Exercise the laptop workspace view with a real Herdr TUI and a local SSH stand-in."""

import fcntl
import json
import os
import pty
import select
import signal
import struct
import subprocess
import sys
import tempfile
import termios
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HOST = "workspace-test-host"


def fixture():
    spaces, terminals = [], []
    for name, count in (("nix-home", 2), ("pml", 3), ("amphion", 4)):
        tabs = []
        for i in range(count):
            blocks = []
            for j in range(1 if (name, i) == ("nix-home", 1) else 2):
                address = "t" + str(len(terminals) + 1)
                terminals.append({"address": address, "name": name + "-" + address})
                blocks.append(
                    {
                        "type": "block",
                        "content": {"terminal": address},
                        "size": {"weight": (0.6, 0.4)[j]},
                    }
                )
            tabs.append(
                {
                    "name": str(i + 1),
                    "root": {"type": "column" if i == 2 else "row", "children": blocks},
                }
            )
        spaces.append({"name": name, "tabs": tabs})
    return spaces, terminals


def fake_ssh(args):
    with open(os.environ["VIEW_CALLS"], "a") as out:
        print(json.dumps(args), file=out)
    if os.environ.get("VIEW_OFFLINE"):
        return 255
    if args == ["-T", HOST, "exec ~/.local/bin/herdr-core connect"]:
        spaces, terms = fixture()
        for line in sys.stdin:
            req = json.loads(line)
            if req["method"] == "doc.get":
                result = {"value": {"spaces": spaces}}
            elif req["method"] == "terminal.list":
                result = {"terminals": terms}
            else:
                return 2
            print(json.dumps({"jsonrpc": "2.0", "id": req["id"], "result": result}), flush=True)
        return 0
    prefix = "exec ~/.local/bin/herdr-core attach "
    if args[:-1] == ["-t", "-o", "ControlPath=none", HOST] and args[-1].startswith(prefix):
        print("attached-" + args[-1].removeprefix(prefix), flush=True)
        for line in sys.stdin:
            print("remote-" + line.strip(), flush=True)
        return 0
    return 7


def open_view(env):
    pid, fd = pty.fork()
    if pid == 0:
        fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack("HHHH", 35, 140, 0, 0))
        cmd = str(ROOT / "bin/pml-dev")
        os.execve(cmd, [cmd, "herdr"], env)
    return pid, fd


def wait(check, fd):
    end = time.monotonic() + 12
    screen = b""
    while time.monotonic() < end:
        result = check()
        if result:
            return result
        if select.select([fd], [], [], 0.1)[0]:
            try:
                screen += os.read(fd, 32768)
            except OSError:
                break
    raise AssertionError("laptop view did not become ready: " + repr(screen[-350:]))


def main():
    with tempfile.TemporaryDirectory(prefix="hc-v-") as temp:
        base = Path(temp)
        for name in ("bin", "home", "cfg", "state", "data", "runtime"):
            (base / name).mkdir(mode=0o700)
        (base / "bin/ssh").symlink_to(Path(__file__).resolve())
        env = dict(
            os.environ,
            PATH=str(base / "bin") + ":" + os.environ["PATH"],
            HOME=str(base / "home"),
            XDG_CONFIG_HOME=str(base / "cfg"),
            XDG_STATE_HOME=str(base / "state"),
            XDG_DATA_HOME=str(base / "data"),
            XDG_RUNTIME_DIR=str(base / "runtime"),
            DEVSERVER_HOST=HOST,
            VIEW_CALLS=str(base / "calls"),
            TERM="xterm-256color",
            SHELL="/bin/sh",
            HERDR_SOCKET_PATH=str(base / "wrong.sock"),
        )
        env.pop("HERDR_CONFIG_PATH", None)
        clean = {k: v for k, v in env.items() if not k.startswith("HERDR_")}
        result = subprocess.run(
            [ROOT / "bin/pml-dev", "herdr"],
            env=dict(env, VIEW_OFFLINE="1"),
            capture_output=True,
            timeout=8,
            check=False,
        )
        assert result.returncode == 255, (result.returncode, result.stderr)
        assert not list((base / "cfg").rglob("herdr.sock"))
        clients = []
        try:
            clients.append(open_view(env))

            def named():
                for p in (base / "state/nix-home/herdr-views").glob("*"):
                    if p.is_file() and not p.suffix:
                        return p.read_text().strip()

            name = wait(named, clients[0][1])

            def tui(*args):
                return subprocess.check_output(
                    ["herdr", "--session", name, *args], env=clean, text=True, timeout=5
                )

            def snapshot():
                return json.loads(tui("api", "snapshot"))["result"]["snapshot"]

            wanted, terms = fixture()
            a = snapshot()
            assert [w["label"] for w in a["workspaces"]] == [w["name"] for w in wanted]
            assert [w["tab_count"] for w in a["workspaces"]] == [2, 3, 4]
            assert [w["pane_count"] for w in a["workspaces"]] == [3, 6, 8]
            for w, actual in zip(wanted, a["workspaces"]):
                tabs = [t for t in a["tabs"] if t["workspace_id"] == actual["workspace_id"]]
                assert [t["label"] for t in tabs] == [t["name"] for t in w["tabs"]]
                for t, src in zip(tabs, w["tabs"]):
                    layout = next(l for l in a["layouts"] if l["tab_id"] == t["tab_id"])
                    if len(src["root"]["children"]) > 1:
                        (split,) = layout["splits"]
                        assert split["direction"] == (
                            "down" if src["root"]["type"] == "column" else "right"
                        )
                        assert abs(split["ratio"] - 0.6) < 0.00001

            def all_attached():
                return all(
                    ("attached-" + t["address"])
                    in tui("pane", "read", p["pane_id"], "--format", "text")
                    for p, t in zip(a["panes"], terms, strict=True)
                )

            wait(all_attached, clients[0][1])
            pane = a["panes"][0]["pane_id"]
            tui("pane", "run", pane, "from-laptop")
            wait(
                lambda: "remote-from-laptop" in tui("pane", "read", pane, "--format", "text"),
                clients[0][1],
            )
            before = [p["terminal_id"] for p in a["panes"]]
            clients.append(open_view(env))
            second = b""
            deadline = time.monotonic() + 8
            while time.monotonic() < deadline and b"amphion" not in second:
                if select.select([clients[-1][1]], [], [], 0.2)[0]:
                    second += os.read(clients[-1][1], 32768)
            assert b"amphion" in second and b"nix-home" in second
            assert before == [p["terminal_id"] for p in snapshot()["panes"]]
            calls = [json.loads(line) for line in (base / "calls").read_text().splitlines()]
            assert (
                sum(c[-1].startswith("exec ~/.local/bin/herdr-core attach ") for c in calls) == 17
            )
            assert not any(
                "herdr --remote" in arg or arg.endswith("herdr server")
                for call in calls
                for arg in call
            )
            print(
                "The laptop TUI restored 3 workspaces, 9 tabs, 8 splits and 17 attached panes. Reopening reused the same terminals."
            )
        finally:
            # Stop only test-owned servers before their temporary config disappears.
            for path in (base / "cfg").rglob("herdr.sock"):
                subprocess.run(
                    ["herdr", "--session", path.parent.name, "server", "stop"],
                    env=clean,
                    capture_output=True,
                    timeout=8,
                    check=False,
                )
            for pid, fd in clients:
                os.close(fd)
                try:
                    os.kill(pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass
                os.waitpid(pid, 0)


if __name__ == "__main__":
    if Path(sys.argv[0]).name == "ssh":
        sys.exit(fake_ssh(sys.argv[1:]))
    main()
