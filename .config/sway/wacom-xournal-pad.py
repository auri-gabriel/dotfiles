#!/usr/bin/env python3
"""Map Wacom Intuos pad buttons to Xournal++ shortcuts when Xournal++ is focused."""

import fcntl
import json
import os
import selectors
import subprocess
import sys
from pathlib import Path

import evdev
from evdev import UInput, ecodes


PAD_DEVICE = "/dev/input/by-id/usb-Wacom_Co._Ltd._Intuos_PS-if01-event-mouse"
PEN_DEVICE = "/dev/input/by-id/usb-Wacom_Co._Ltd._Intuos_PS-event-mouse"
LOCK_PATH = Path("/tmp") / f"wacom-xournal-pad-{os.getuid()}.lock"
XOURNAL_APP_IDS = {"com.github.xournalpp.xournalpp", "xournalpp"}

# The Intuos S 2 pad reports these buttons as standard evdev mouse buttons.
PAD_BUTTON_SHORTCUTS = {
    evdev.ecodes.BTN_LEFT: ("ctrl", "shift", "p"),
    evdev.ecodes.BTN_RIGHT: ("ctrl", "shift", "e"),
    evdev.ecodes.BTN_FORWARD: ("ctrl", "z"),
    evdev.ecodes.BTN_BACK: ("ctrl", "y"),
}

# The pen reports two side buttons independently from the pad.
PEN_BUTTON_SHORTCUTS = {
    evdev.ecodes.BTN_STYLUS: ("ctrl", "shift", "e"),
    evdev.ecodes.BTN_STYLUS2: ("ctrl", "z"),
}


def focused_app_id() -> str | None:
    try:
        result = subprocess.run(
            ["swaymsg", "-t", "get_tree"],
            check=True,
            capture_output=True,
            text=True,
        )
        tree = json.loads(result.stdout)
    except (OSError, subprocess.SubprocessError, json.JSONDecodeError):
        return None

    def find_focused(node: object) -> str | None:
        if not isinstance(node, dict):
            return None
        if node.get("focused") is True:
            app_id = node.get("app_id")
            if isinstance(app_id, str):
                return app_id
            properties = node.get("window_properties")
            if isinstance(properties, dict):
                window_class = properties.get("class")
                if isinstance(window_class, str):
                    return window_class
        for child_key in ("nodes", "floating_nodes"):
            children = node.get(child_key, [])
            if isinstance(children, list):
                for child in children:
                    app_id = find_focused(child)
                    if app_id is not None:
                        return app_id
        return None

    return find_focused(tree)


KEY_CODES = {
    "ctrl": ecodes.KEY_LEFTCTRL,
    "shift": ecodes.KEY_LEFTSHIFT,
    "e": ecodes.KEY_E,
    "p": ecodes.KEY_P,
    "y": ecodes.KEY_Y,
    "z": ecodes.KEY_Z,
}


def send_shortcut_with_uinput(keyboard: UInput, shortcut: tuple[str, ...]) -> None:
    modifiers = shortcut[:-1]
    key = shortcut[-1]
    for modifier in modifiers:
        keyboard.write(ecodes.EV_KEY, KEY_CODES[modifier], 1)
    keyboard.write(ecodes.EV_KEY, KEY_CODES[key], 1)
    keyboard.write(ecodes.EV_KEY, KEY_CODES[key], 0)
    for modifier in reversed(modifiers):
        keyboard.write(ecodes.EV_KEY, KEY_CODES[modifier], 0)
    keyboard.syn()


def main() -> int:
    lock_file = LOCK_PATH.open("w")
    try:
        fcntl.flock(lock_file, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return 0

    try:
        pad = evdev.InputDevice(PAD_DEVICE)
        pen = evdev.InputDevice(PEN_DEVICE)
    except (FileNotFoundError, PermissionError, OSError) as error:
        print(f"Cannot open Wacom input device: {error}", file=sys.stderr)
        return 1

    keyboard_caps = {
        ecodes.EV_KEY: list(KEY_CODES.values()),
    }
    with UInput(keyboard_caps, name="Wacom Xournal++ Pad") as keyboard:
        selector = selectors.DefaultSelector()
        selector.register(pad, selectors.EVENT_READ, PAD_BUTTON_SHORTCUTS)
        selector.register(pen, selectors.EVENT_READ, PEN_BUTTON_SHORTCUTS)
        while True:
            for selected, _ in selector.select():
                for event in selected.fileobj.read():
                    if event.type != evdev.ecodes.EV_KEY or event.value != 1:
                        continue
                    shortcut = selected.data.get(event.code)
                    if shortcut and focused_app_id() in XOURNAL_APP_IDS:
                        send_shortcut_with_uinput(keyboard, shortcut)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
