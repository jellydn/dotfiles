#!/usr/bin/env python3
"""Test dinky's assign-workspaces.sh against a stub dinky."""
from pathlib import Path
import os
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "macos/.config/dinky/assign-workspaces.sh"
FORMAT = (
    "%{window-id}%{tab}%{workspace}%{tab}%{app-bundle-id}%{tab}"
    "%{app-name}%{tab}%{window-title}%{newline}"
)

CONFIG = """
[[rules]]
app-id = 'com.apple.finder'
run = 'layout floating'

[[rules]]
app-id = 'com.example.mail'
run = 'move-window-to-workspace 4 --follow'

[[rules]]
app-id = 'com.example.chat'
run = ['layout tiles', 'move-window-to-workspace 7']  # a list form

[[rules]]
app-name = '^Orca$'
run = 'move-window-to-workspace 9 --follow'
"""

# id, workspace, bundle ID, app name, title
WINDOWS = [
    ("1", "4", "com.example.mail", "Mail", "Inbox"),
    ("2", "7", "com.example.mail", "Mail", "Reply"),
    ("3", "9", "com.example.chat", "Chat", "Team"),
    ("4", "2", "com.example.other", "Orca", "Task"),
    ("5", "5", "com.example.finder", "Finder", "Home"),
    ("6", "5", "com.example.other", "Other", "Notes"),
    ("7", "7", "com.example.other", "OrcaX", "Not a match"),
]

STUB = """#!/bin/sh
calls="{calls}"
windows="{windows}"
case "$1" in
    list-workspaces) echo 1 ;;
    list-windows)
        shift
        found=""
        for arg in "$@"; do [ "$arg" = "{format}" ] && found=1; done
        [ -n "$found" ] || {{ echo "missing --format" >&2; exit 1; }}
        cat "$windows"
        ;;
    move-window-to-workspace)
        [ "$3" = "--window-id" ] || {{ echo "missing --window-id" >&2; exit 1; }}
        echo "$2 $4" >>"$calls"
        awk -F'\\t' -v id="$4" -v ws="$2" 'BEGIN {{ OFS = "\\t" }} $1 == id {{ $2 = ws }} {{ print }}' \\
            "$windows" >"$windows.new" && mv "$windows.new" "$windows"
        echo "moved window $4 to workspace $2"
        ;;
    *) echo "unexpected command: $1" >&2; exit 1 ;;
esac
"""


class AssignWorkspacesTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="dotfiles-dinky-")
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name)
        self.config = self.base / "dinky.toml"
        self.config.write_text(CONFIG)
        self.calls = self.base / "calls"
        self.log = self.base / "assign.log"
        self.windows = self.base / "windows"
        self.windows.write_text(
            "".join("\t".join(row) + "\n" for row in WINDOWS)
        )

        stub = self.base / "dinky"
        stub.write_text(
            STUB.format(calls=self.calls, windows=self.windows, format=FORMAT)
        )
        stub.chmod(0o755)
        self.env = {
            **os.environ,
            "PATH": f"{self.base}:/usr/bin:/bin",
            "DINKY_CONFIG": str(self.config),
            "DINKY_ASSIGN_LOG": str(self.log),
            "DINKY_ASSIGN_PASSES": "0",
        }

    def run_script(self):
        return subprocess.run(
            ["/bin/bash", str(SCRIPT)],
            env=self.env,
            capture_output=True,
            text=True,
            check=False,
        )

    def moves(self):
        if not self.calls.exists():
            return []
        return self.calls.read_text().split("\n")[:-1]

    def test_moves_only_windows_on_the_wrong_workspace(self):
        result = self.run_script()
        self.assertEqual(result.returncode, 0, result.stderr)
        # Mail and Chat by id, Orca by anchored name. The floating rule, the
        # window already in place and OrcaX are left alone.
        self.assertEqual(sorted(self.moves()), ["4 2", "7 3", "9 4"])

    def test_a_second_run_moves_nothing(self):
        self.run_script()
        before = len(self.moves())
        result = self.run_script()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(self.moves()), before)

    def test_reports_each_pass_in_the_log(self):
        self.run_script()
        self.assertIn("pass 0s: 3 window(s) moved", self.log.read_text())

    def test_quiet_when_the_config_is_missing(self):
        self.env["DINKY_CONFIG"] = str(self.base / "absent.toml")
        result = self.run_script()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.moves(), [])


if __name__ == "__main__":
    unittest.main(verbosity=2)
