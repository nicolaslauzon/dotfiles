#!/usr/bin/python3
import json
import os
import signal
import subprocess
import sys
import threading

DEVICE = "/dev/disk/by-uuid/7075-2843"
MOUNT_POINT = "/mnt/ssd"
I3STATUS_CONFIG = os.path.expanduser("~/.config/i3/i3status/i3status.conf")
BLOCK_NAME = "ssd"
LAUNCHERS = {
    "files": {"label": " Files ", "command": ["nautilus", "--new-window"]},
    "settings": {"label": " Settings ", "command": ["gnome-control-center"], "env": {"XDG_CURRENT_DESKTOP": "GNOME"}},
}
LAUNCHER_COLOR = "#8BE9FD"

i3status = subprocess.Popen(["i3status", "--config", I3STATUS_CONFIG], stdout=subprocess.PIPE, text=True)
output_lock = threading.Lock()
last_line = None


def ssd_is_mounted():
    with open("/proc/self/mounts") as mounts:
        return any(
            fields[1] == MOUNT_POINT and fields[2] != "autofs"
            for fields in (line.split() for line in mounts)
        )


def ssd_block():
    if not os.path.exists(DEVICE):
        return None
    if ssd_is_mounted():
        return {"name": BLOCK_NAME, "full_text": " SSD: mounted ", "color": "#FFB86C"}
    return {"name": BLOCK_NAME, "full_text": " SSD: safe to unplug ", "color": "#50FA7B"}


def launcher_blocks():
    return [
        {"name": name, "full_text": launcher["label"], "color": LAUNCHER_COLOR}
        for name, launcher in LAUNCHERS.items()
    ]


def launch(name):
    launcher = LAUNCHERS[name]
    subprocess.Popen(
        launcher["command"],
        env={**os.environ, **launcher.get("env", {})},
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    )


def emit(prefix, blocks):
    block = ssd_block()
    with output_lock:
        sys.stdout.write(prefix + json.dumps(launcher_blocks() + ([block] if block else []) + blocks) + "\n")
        sys.stdout.flush()


def notify(message):
    subprocess.run(["notify-send", "-a", "SSD", "SSD", message])


def toggle_mount():
    if ssd_is_mounted():
        result = subprocess.run(
            ["systemctl", "stop", "ssd-pin.service", "mnt-ssd.mount"], capture_output=True, text=True
        )
        if ssd_is_mounted():
            busy = subprocess.run(["fuser", "-vm", MOUNT_POINT], capture_output=True, text=True).stderr
            notify("Still mounted, something is using it:\n" + (busy or result.stderr))
    else:
        result = subprocess.run(["systemctl", "start", "ssd-pin.service"], capture_output=True, text=True)
        if result.returncode != 0:
            notify("Mount failed:\n" + result.stderr)
    i3status.send_signal(signal.SIGUSR1)


def listen_for_clicks():
    for line in sys.stdin:
        line = line.strip().lstrip("[,")
        if not line:
            continue
        try:
            click = json.loads(line)
        except json.JSONDecodeError:
            continue
        if click.get("name") == BLOCK_NAME and click.get("button") == 1:
            threading.Thread(target=toggle_mount, daemon=True).start()
        elif click.get("name") in LAUNCHERS and click.get("button") == 1:
            launch(click["name"])


def forward_i3status():
    header = json.loads(i3status.stdout.readline())
    header["click_events"] = True
    print(json.dumps(header), flush=True)
    for line in i3status.stdout:
        stripped = line.strip()
        if stripped.startswith(",["):
            emit(",", json.loads(stripped[1:]))
        elif stripped.startswith("["):
            if stripped == "[":
                print("[", flush=True)
            else:
                emit("", json.loads(stripped))
        else:
            print(line, end="", flush=True)


threading.Thread(target=listen_for_clicks, daemon=True).start()
forward_i3status()
