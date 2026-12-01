"""Regression checks for focused-pane resizing in Core's shared layout."""

import io
import json
import runpy
import unittest
from pathlib import Path
from types import SimpleNamespace

helper = runpy.run_path(str(Path(__file__).resolve().parents[1] / "libexec/rodeo-resize.py"))
resize = helper["resize"]


def block(name, **fields):
    return {"id": name, "type": "block", **fields}


def split(axis, *children, **fields):
    return {"id": f"{axis}-{children[0]['id']}", "type": axis, "children": children, **fields}


def weights(node):
    return [child.get("size", {}).get("weight", 1) for child in node["children"]]


class ResizeTest(unittest.TestCase):
    def test_middle_pane_moves_each_adjacent_border(self):
        middle = split("row", block("a"), block("b"), block("c"))
        outer = split("row", block("left"), middle, block("right"))
        self.assertTrue(resize(outer, "b", "grow"))
        self.assertEqual(weights(middle), [.85, 1.3, .85])
        self.assertEqual(weights(outer), [1, 1, 1])
        self.assertTrue(resize(outer, "b", "shrink"))
        self.assertEqual(weights(middle), [1, 1, 1])

    def test_nested_split_skips_hidden_siblings_and_locked_borders(self):
        column = split("column", block("top"), block("hidden", hidden=True), block("bottom"))
        row = split("row", block("left"), column, resizable=False)
        resize(row, "bottom", "grow")
        self.assertEqual(weights(row), [1, 1])
        self.assertEqual(weights(column), [.9, 1, 1.1])
        self.assertNotIn("size", column["children"][1])
        self.assertFalse(resize(row, "hidden", "grow"))
        self.assertFalse(resize(row, "closed", "shrink"))
        self.assertFalse(resize(split("row", block("only")), "only", "shrink"))

    def test_fixed_size_keeps_its_unit_and_respects_limits(self):
        fixed = block("fixed", size={"px": 100}, min=90, max=108)
        flex = block("flex")
        row = split("row", fixed, flex)
        resize(row, "flex", "shrink")
        self.assertEqual(fixed["size"], {"px": 108})
        self.assertFalse(resize(row, "fixed", "grow"))
        resize(row, "flex", "grow")
        resize(row, "fixed", "shrink")
        self.assertEqual(fixed["size"], {"px": 90})
        self.assertNotIn("size", flex)
        other = block("other", size={"px": 210})
        resize(split("column", fixed, other), "fixed", "grow")
        self.assertEqual([fixed["size"], other["size"]], [{"px": 105}, {"px": 195}])

    def test_a_conflict_preserves_the_other_clients_edit(self):
        def doc(version, title):
            root = split("row", block("left"), block("right"))
            tab = {"id": "t", "name": title, "root": root}
            return {"version": version, "value": {"spaces": [{"id": "w", "tabs": [tab]}]}}

        replies = [{"result": doc(3, "old")}, {"error": {"data": {"kind": "conflict"}}},
                   {"result": doc(4, "renamed")}, {"result": {"version": 5}}]
        core = SimpleNamespace(stdin=io.StringIO(), stdout=io.StringIO(
            "".join(json.dumps(reply) + "\n" for reply in replies)))
        helper["update"](core, "w", "t", "right", "grow")
        calls = [json.loads(line) for line in core.stdin.getvalue().splitlines()]
        self.assertEqual([c["method"] for c in calls], ["doc.get", "doc.set"] * 2)
        saved = calls[-1]["params"]
        self.assertEqual(saved["version"], 4)
        tab = saved["value"]["spaces"][0]["tabs"][0]
        self.assertEqual(tab["name"], "renamed")
        self.assertEqual(weights(tab["root"]), [.9, 1.1])


if __name__ == "__main__":
    unittest.main()
