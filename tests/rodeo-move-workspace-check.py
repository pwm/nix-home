"""Regression checks for moving the focused workspace in Core's shared layout."""

import io
import json
import runpy
import unittest
from pathlib import Path
from types import SimpleNamespace

helper = runpy.run_path(str(Path(__file__).resolve().parents[1] / "libexec/rodeo-move-workspace.py"))
move = helper["move"]


def ids(spaces):
    return [space["id"] for space in spaces]


def spaces(*names):
    return [{"id": name, "tabs": []} for name in names]


class MoveTest(unittest.TestCase):
    def test_up_and_down_swap_with_the_neighbour(self):
        layout = spaces("a", "b", "c")
        self.assertTrue(move(layout, "b", "up"))
        self.assertEqual(ids(layout), ["b", "a", "c"])
        self.assertTrue(move(layout, "b", "down"))
        self.assertTrue(move(layout, "b", "down"))
        self.assertEqual(ids(layout), ["a", "c", "b"])

    def test_the_ends_and_unknown_workspaces_stay_put(self):
        layout = spaces("a", "b")
        self.assertFalse(move(layout, "a", "up"))
        self.assertFalse(move(layout, "b", "down"))
        self.assertFalse(move(layout, "gone", "up"))
        self.assertFalse(move(spaces("only"), "only", "down"))
        self.assertFalse(move([], "a", "up"))
        self.assertEqual(ids(layout), ["a", "b"])

    def test_a_conflict_preserves_the_other_clients_edit(self):
        def doc(version, name):
            layout = spaces("a", "b", "c")
            layout[2]["name"] = name
            return {"version": version, "value": {"spaces": layout}}

        replies = [{"result": doc(3, "old")}, {"error": {"data": {"kind": "conflict"}}},
                   {"result": doc(4, "renamed")}, {"result": {"version": 5}}]
        core = SimpleNamespace(stdin=io.StringIO(), stdout=io.StringIO(
            "".join(json.dumps(reply) + "\n" for reply in replies)))
        helper["update"](core, "b", "up")
        calls = [json.loads(line) for line in core.stdin.getvalue().splitlines()]
        self.assertEqual([c["method"] for c in calls], ["doc.get", "doc.set"] * 2)
        saved = calls[-1]["params"]
        self.assertEqual(saved["version"], 4)
        self.assertEqual(ids(saved["value"]["spaces"]), ["b", "a", "c"])
        self.assertEqual(saved["value"]["spaces"][2]["name"], "renamed")

    def test_nothing_is_written_when_nothing_moves(self):
        replies = [{"result": {"version": 1, "value": {"spaces": spaces("a")}}}]
        core = SimpleNamespace(stdin=io.StringIO(), stdout=io.StringIO(
            "".join(json.dumps(reply) + "\n" for reply in replies)))
        helper["update"](core, "a", "down")
        calls = [json.loads(line) for line in core.stdin.getvalue().splitlines()]
        self.assertEqual([c["method"] for c in calls], ["doc.get"])


if __name__ == "__main__":
    unittest.main()
