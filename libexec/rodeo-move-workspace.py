"""Move Rodeo's focused workspace one place up or down in Herdr Core's layout.

Rodeo lists a machine's workspaces in the order of the spaces in that
machine's shared "herdr-app" layout document, so swapping two neighbours
there moves the workspace in every client. Rodeo runs a shell key command on
the focused workspace's machine, with the workspace in HERDR_ACTIVE_WORKSPACE_ID.
"""

import json
import os
import subprocess
import sys


def move(spaces, workspace, direction):
    """Swap the workspace with its neighbour. The first and last stay put."""
    index = next((i for i, space in enumerate(spaces) if space.get("id") == workspace), None)
    if index is None:
        return False
    other = index - 1 if direction == "up" else index + 1
    if not 0 <= other < len(spaces):
        return False
    spaces[index], spaces[other] = spaces[other], spaces[index]
    return True


def rpc(core, method, params):
    request = {"jsonrpc": "2.0", "id": 1, "method": method, "params": params}
    core.stdin.write(json.dumps(request) + "\n")
    core.stdin.flush()
    line = core.stdout.readline()
    if not line:
        raise RuntimeError(f"Core disconnected during {method}")
    reply = json.loads(line)
    if "error" in reply:
        error = reply["error"]
        if method == "doc.set" and error.get("data", {}).get("kind") == "conflict":
            return None
        raise RuntimeError(error["message"])
    return reply["result"]


def update(core, workspace, direction):
    for _ in range(12):
        doc = rpc(core, "doc.get", {"name": "herdr-app"})
        layout = doc["value"] or {}
        if not move(layout.get("spaces", []), workspace, direction):
            return
        # Another client may edit this document between the read and write.
        # On conflict, find the workspace again in the new layout.
        saved = rpc(core, "doc.set", {"name": "herdr-app", "version": doc["version"], "value": layout})
        if saved is not None:
            return
    raise RuntimeError("Core's layout kept changing during the move")


def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("up", "down"):
        sys.exit("usage: rodeo-move-workspace up|down")
    workspace = os.environ.get("HERDR_ACTIVE_WORKSPACE_ID")
    if not workspace:
        sys.exit("rodeo-move-workspace needs Rodeo's focused workspace")
    with subprocess.Popen([sys.argv[1], "connect"], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                          text=True) as core:
        try:
            update(core, workspace, sys.argv[2])
        finally:
            core.stdin.close()


if __name__ == "__main__":
    main()
