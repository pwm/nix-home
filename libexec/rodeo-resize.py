"""Grow or shrink Rodeo's focused pane in the shared Herdr Core layout."""

import json
import os
import subprocess
import sys


def path_to(node, pane):
    """Return (container, visible children, focused index) from the pane out."""
    if node.get("hidden"):
        return None
    if node["id"] == pane:
        return []
    children = [child for child in node.get("children", []) if not child.get("hidden")]
    for index, child in enumerate(children):
        path = path_to(child, pane)
        if path is not None:
            path.append((node, children, index))
            return path
    return None


def size(node, unit):
    return (node.get("size") or {}).get(unit, 1 if unit == "weight" else None)


def move_border(receiver, donor, children):
    # Weighted dividers move by 5% of the split. Leave each side at least
    # 10% of the pair, as Rodeo's built-in directional resize does.
    fixed = [node for node in (receiver, donor) if size(node, "px") is not None]
    if len(fixed) == 1:
        # A fixed pane takes pixels directly from the flexible space. Core's
        # document has no client viewport, so move this border by 16 pixels.
        node = fixed[0]
        old = size(node, "px")
        if node is receiver:
            limit = node.get("max")
            new = old + 16 if limit is None else max(old, min(old + 16, limit))
        else:
            limit = node.get("min")
            new = min(old, max(old - 16, 1 if limit is None else limit))
        if new == old:
            return False
        node["size"]["px"] = new
        return True

    unit = "px" if fixed else "weight"
    receiver_size, donor_size = size(receiver, unit), size(donor, unit)
    pair_size = receiver_size + donor_size
    if fixed:
        step = max(1, round(0.05 * pair_size))
        limit = receiver.get("max")
        if limit is not None:
            step = min(step, limit - receiver_size)
        floor = max(donor.get("min") or 1, 0.1 * pair_size)
    else:
        step = 0.05 * sum(size(child, unit) for child in children if size(child, "px") is None)
        floor = 0.1 * pair_size
    delta = min(step, donor_size - floor)
    if delta <= 1e-12:
        return False
    for node, value in ((receiver, receiver_size + delta), (donor, donor_size - delta)):
        node["size"] = {**(node.get("size") or {}), unit: round(value, 12)}
    return True


def resize(root, pane, mode):
    moved = False
    seen = set()
    for parent, children, index in path_to(root, pane) or []:
        axis = parent["type"]
        if axis not in ("row", "column"):
            continue
        for side in (-1, 1):
            neighbor = index + side
            if not 0 <= neighbor < len(children) or (axis, side) in seen:
                continue
            # Only the closest divider on a given side borders this pane.
            seen.add((axis, side))
            if parent.get("resizable") is False:
                continue
            receiver, donor = children[index], children[neighbor]
            if mode == "shrink":
                receiver, donor = donor, receiver
            if move_border(receiver, donor, children):
                moved = True
    return moved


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


def update(core, workspace, tab, pane, mode):
    for _ in range(12):
        doc = rpc(core, "doc.get", {"name": "herdr-app"})
        layout = doc["value"] or {}
        root = next((
            item["root"] for space in layout.get("spaces", []) if space["id"] == workspace
            for item in space["tabs"] if item["id"] == tab
        ), None)
        if root is None or not resize(root, pane, mode):
            return
        # Another client may edit this document between the read and write.
        # On conflict, find the same pane again in the new layout.
        saved = rpc(core, "doc.set", {"name": "herdr-app", "version": doc["version"], "value": layout})
        if saved is not None:
            return
    raise RuntimeError("Core's layout kept changing during the resize")


def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("grow", "shrink"):
        sys.exit("usage: rodeo-resize grow|shrink")
    focus = [os.environ.get(f"HERDR_ACTIVE_{field}_ID") for field in ("WORKSPACE", "TAB", "PANE")]
    if not all(focus):
        sys.exit("rodeo-resize needs Rodeo's focused workspace, tab and pane")
    with subprocess.Popen([sys.argv[1], "connect"], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                          text=True) as core:
        try:
            update(core, *focus, sys.argv[2])
        finally:
            core.stdin.close()


if __name__ == "__main__":
    main()
