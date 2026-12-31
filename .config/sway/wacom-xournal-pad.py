#!/usr/bin/env python3
"""Map Wacom Intuos pad buttons to Xournal++ shortcuts when Xournal++ is focused."""

import fcntl
import json
import os
import selectors
import subprocess
import sys
import time
from pathlib import Path

import evdev
from evdev import UInput, ecodes


PAD_DEVICE = "/dev/input/by-id/usb-Wacom_Co._Ltd._Intuos_PS-if01-event-mouse"
PEN_DEVICE = "/dev/input/by-id/usb-Wacom_Co._Ltd._Intuos_PS-event-mouse"
PEN_IDENTIFIER = "1386:827:Wacom_Intuos_S_2_Pen"
LOCK_PATH = Path("/tmp") / f"wacom-xournal-pad-{os.getuid()}.lock"
XOURNAL_APP_IDS = {"com.github.xournalpp.xournalpp", "xournalpp"}
SCROLL_UNITS_PER_EVENT = 80
PAN_UNITS_PER_PIXEL = 4
ZOOM_UNITS_PER_STEP = 300

# The Intuos S 2 pad reports these buttons as standard evdev mouse buttons.
PAD_BUTTON_SHORTCUTS = {
    evdev.ecodes.BTN_LEFT: ("ctrl", "shift", "p"),
    evdev.ecodes.BTN_RIGHT: ("ctrl", "shift", "e"),
    evdev.ecodes.BTN_FORWARD: ("ctrl", "z"),
    evdev.ecodes.BTN_BACK: ("ctrl", "y"),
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
    "a": ecodes.KEY_A,
    "e": ecodes.KEY_E,
    "equal": ecodes.KEY_EQUAL,
    "minus": ecodes.KEY_MINUS,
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


def send_scroll(pointer: UInput, horizontal: int, vertical: int) -> None:
    if horizontal:
        pointer.write(ecodes.EV_REL, ecodes.REL_HWHEEL, horizontal)
    if vertical:
        pointer.write(ecodes.EV_REL, ecodes.REL_WHEEL, vertical)
    if horizontal or vertical:
        pointer.syn()


def send_motion(pointer: UInput, horizontal: int, vertical: int) -> None:
    if horizontal:
        pointer.write(ecodes.EV_REL, ecodes.REL_X, horizontal)
    if vertical:
        pointer.write(ecodes.EV_REL, ecodes.REL_Y, vertical)
    if horizontal or vertical:
        pointer.syn()


def set_pen_events(enabled: bool) -> None:
    subprocess.run(
        [
            "swaymsg",
            "input",
            PEN_IDENTIFIER,
            "events",
            "enabled" if enabled else "disabled",
        ],
        check=False,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def run_devices(pad: evdev.InputDevice, pen: evdev.InputDevice) -> None:
    keyboard_caps = {
        ecodes.EV_KEY: list(KEY_CODES.values()),
    }
    pointer_caps = {
        ecodes.EV_KEY: [ecodes.BTN_MIDDLE],
        ecodes.EV_REL: [
            ecodes.REL_HWHEEL,
            ecodes.REL_WHEEL,
            ecodes.REL_X,
            ecodes.REL_Y,
        ],
    }
    with (
        UInput(keyboard_caps, name="Wacom Xournal++ Pad") as keyboard,
        UInput(pointer_caps, name="Wacom Pen Scroll") as pointer,
    ):
        selector = selectors.DefaultSelector()
        selector.register(pad, selectors.EVENT_READ, PAD_BUTTON_SHORTCUTS)
        selector.register(pen, selectors.EVENT_READ, {})
        scroll_active = False
        last_x = None
        last_y = None
        remainder_x = 0
        remainder_y = 0
        pan_remainder_x = 0
        pan_remainder_y = 0
        zoom_remainder_y = 0
        pen_mode = None
        pen_touching = False
        stylus_button_held = False
        while True:
            for selected, _ in selector.select():
                for event in selected.fileobj.read():
                    if selected.fileobj is pen and event.type == ecodes.EV_ABS:
                        if event.code == ecodes.ABS_X:
                            delta_x = 0 if last_x is None else event.value - last_x
                            if pen_mode == "pan":
                                pan_remainder_x += delta_x
                            elif pen_mode == "scroll":
                                remainder_x += delta_x
                            last_x = event.value
                        elif event.code == ecodes.ABS_Y:
                            delta_y = 0 if last_y is None else event.value - last_y
                            if pen_mode == "pan":
                                pan_remainder_y += delta_y
                            elif pen_mode == "scroll":
                                remainder_y += delta_y
                            elif pen_mode == "zoom":
                                zoom_remainder_y += delta_y
                            last_y = event.value

                        if pen_mode == "pan":
                            horizontal = int(pan_remainder_x / PAN_UNITS_PER_PIXEL)
                            vertical = int(pan_remainder_y / PAN_UNITS_PER_PIXEL)
                            pan_remainder_x -= horizontal * PAN_UNITS_PER_PIXEL
                            pan_remainder_y -= vertical * PAN_UNITS_PER_PIXEL
                            send_motion(pointer, horizontal, vertical)
                        elif pen_mode == "scroll":
                            horizontal = int(remainder_x / SCROLL_UNITS_PER_EVENT)
                            vertical = int(-remainder_y / SCROLL_UNITS_PER_EVENT)
                            remainder_x -= horizontal * SCROLL_UNITS_PER_EVENT
                            remainder_y += vertical * SCROLL_UNITS_PER_EVENT
                            send_scroll(pointer, horizontal, vertical)
                        elif pen_mode == "zoom" and event.code == ecodes.ABS_Y:
                            while zoom_remainder_y <= -ZOOM_UNITS_PER_STEP:
                                send_shortcut_with_uinput(
                                    keyboard, ("ctrl", "equal")
                                )
                                zoom_remainder_y += ZOOM_UNITS_PER_STEP
                            while zoom_remainder_y >= ZOOM_UNITS_PER_STEP:
                                send_shortcut_with_uinput(
                                    keyboard, ("ctrl", "minus")
                                )
                                zoom_remainder_y -= ZOOM_UNITS_PER_STEP
                        continue

                    if event.type != ecodes.EV_KEY:
                        continue

                    if selected.fileobj is pen and event.code == ecodes.BTN_TOUCH:
                        pen_touching = event.value == 1
                        if pen_mode == "scroll_pending" and pen_touching:
                            pen_mode = "scroll"
                            scroll_active = True
                            set_pen_events(False)
                            last_x = None
                            last_y = None
                            remainder_x = 0
                            remainder_y = 0
                        elif pen_mode == "scroll" and not pen_touching:
                            scroll_active = False
                            pen_mode = "scroll_pending" if stylus_button_held else None
                            set_pen_events(True)
                        elif not pen_touching:
                            set_pen_events(True)
                        continue

                    if (
                        selected.fileobj is pen
                        and event.code == ecodes.BTN_TOOL_PEN
                        and event.value == 0
                    ):
                        pen_touching = False
                        scroll_active = False
                        set_pen_events(True)
                        if stylus_button_held:
                            pen_mode = "scroll_pending"
                        else:
                            pen_mode = None
                        continue

                    if selected.fileobj is pen and event.code == ecodes.BTN_STYLUS:
                        if event.value == 1:
                            stylus_button_held = True
                            in_xournal = focused_app_id() in XOURNAL_APP_IDS
                            if in_xournal:
                                pen_mode = "xournal_pan"
                                send_shortcut_with_uinput(
                                    keyboard, ("ctrl", "shift", "a")
                                )
                            else:
                                set_pen_events(False)
                                pen_mode = "scroll" if pen_touching else "scroll_pending"
                                if pen_touching:
                                    scroll_active = True
                                    last_x = None
                                    last_y = None
                                    remainder_x = 0
                                    remainder_y = 0
                        elif event.value == 0:
                            if pen_mode == "xournal_pan":
                                send_shortcut_with_uinput(
                                    keyboard, ("ctrl", "shift", "p")
                                )
                            elif pen_mode == "scroll":
                                pass
                            stylus_button_held = False
                            scroll_active = False
                            pen_mode = None
                            set_pen_events(True)
                        continue

                    if selected.fileobj is pen and event.code == ecodes.BTN_STYLUS2:
                        if event.value == 1 and focused_app_id() in XOURNAL_APP_IDS:
                            pen_mode = "zoom"
                            last_x = None
                            last_y = None
                            remainder_x = 0
                            remainder_y = 0
                            zoom_remainder_y = 0
                            keyboard.write(ecodes.EV_KEY, KEY_CODES["ctrl"], 1)
                            keyboard.syn()
                        elif event.value == 0 and pen_mode == "zoom":
                            keyboard.write(ecodes.EV_KEY, KEY_CODES["ctrl"], 0)
                            keyboard.syn()
                            pen_mode = None
                        continue

                    if event.value != 1:
                        continue
                    shortcut = selected.data.get(event.code)
                    if shortcut and focused_app_id() in XOURNAL_APP_IDS:
                        send_shortcut_with_uinput(keyboard, shortcut)



def main() -> int:
    lock_file = LOCK_PATH.open("w")
    try:
        fcntl.flock(lock_file, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return 0

    while True:
        pad = None
        pen = None
        try:
            pad = evdev.InputDevice(PAD_DEVICE)
            pen = evdev.InputDevice(PEN_DEVICE)
            run_devices(pad, pen)
        except (FileNotFoundError, PermissionError, OSError):
            set_pen_events(True)
            time.sleep(1)
        finally:
            if pad is not None:
                pad.close()
            if pen is not None:
                pen.close()


if __name__ == "__main__":
    raise SystemExit(main())
