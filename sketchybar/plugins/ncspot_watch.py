#!/usr/bin/env python3
"""Relays ncspot's playback state to sketchybar as ncspot_change events.

ncspot publishes a JSON status line on its IPC socket when you connect and on
every playback change. This stays connected and triggers ncspot_change with
STATE (playing/paused/stopped), TRACK and ARTIST. While ncspot isn't running
it retries every RETRY seconds and reports stopped once."""

import json
import os
import socket
import subprocess
import time

SOCK = f"/tmp/ncspot-{os.getuid()}/ncspot.sock"
RETRY = 2.0


def trigger(state, track="", artist=""):
    subprocess.run(["sketchybar", "--trigger", "ncspot_change",
                    f"STATE={state}", f"TRACK={track}", f"ARTIST={artist}"])


def relay(status):
    mode = status.get("mode")
    # Playing/Paused carry timing data as {"Playing": {...}}; others are bare strings
    state = (next(iter(mode)) if isinstance(mode, dict) else str(mode)).lower()
    playable = status.get("playable") or {}
    if state not in ("playing", "paused") or not playable:
        trigger("stopped")
        return
    trigger(state, playable.get("title", ""), ", ".join(playable.get("artists", [])))


stopped_sent = False
while True:
    try:
        # Keep the socket open without writing: ncspot drops the connection
        # once it reads EOF from us.
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
            s.connect(SOCK)
            stopped_sent = False
            for line in s.makefile("r", encoding="utf-8"):
                try:
                    relay(json.loads(line))
                except (ValueError, StopIteration):
                    continue
    except OSError:
        pass
    if not stopped_sent:
        trigger("stopped")
        stopped_sent = True
    time.sleep(RETRY)
