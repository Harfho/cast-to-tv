#!/usr/bin/env python3
"""Shared config and named profiles for the cast-to-TV tools."""
import json
import os
import shutil
import signal
import time

CONFIG_DIR = os.path.join(
    os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config"),
    "cast-to-tv",
)
CONFIG_PATH = os.path.join(CONFIG_DIR, "config.json")

CACHE_NAMES = {
    "Cache", "Code Cache", "GPUCache", "ShaderCache",
    "GrShaderCache", "startupCache", "thumbnails",
    "OfflineCache", "cache2",
}


def load():
    try:
        with open(CONFIG_PATH) as f:
            return json.load(f)
    except (OSError, ValueError):
        return {"profiles": {}}


def save(cfg):
    os.makedirs(CONFIG_DIR, exist_ok=True)
    with open(CONFIG_PATH, "w") as f:
        json.dump(cfg, f, indent=2)


def list_profiles():
    return sorted(load().get("profiles", {}).keys())


def get_profile(name):
    return load().get("profiles", {}).get(name)


def set_profile(name, data):
    cfg = load()
    cfg.setdefault("profiles", {})[name] = data
    save(cfg)


def truncate_logs(*paths):
    for path in paths:
        try:
            with open(path, "w"):
                pass
        except OSError:
            pass


def clear_browser_caches(root):
    if not root or not os.path.isdir(root):
        return
    for dirpath, dirnames, _ in os.walk(root):
        for name in list(dirnames):
            if name in CACHE_NAMES:
                shutil.rmtree(os.path.join(dirpath, name), ignore_errors=True)
                dirnames.remove(name)


def cleanup_stale_pid(pidfile):
    try:
        with open(pidfile) as f:
            pids = [int(x) for x in f.read().split() if x.isdigit()]
    except (OSError, ValueError):
        return
    for pid in pids:
        for killer in (lambda p: os.killpg(p, signal.SIGTERM),
                       lambda p: os.kill(p, signal.SIGTERM)):
            try:
                killer(pid)
                break
            except (ProcessLookupError, PermissionError, OSError):
                continue
        # Give it a moment, then force kill.
        try:
            os.kill(pid, 0)
        except ProcessLookupError:
            continue
        except (PermissionError, OSError):
            pass
        time.sleep(0.2)
        try:
            os.killpg(pid, signal.SIGKILL)
        except (ProcessLookupError, PermissionError, OSError):
            try:
                os.kill(pid, signal.SIGKILL)
            except (ProcessLookupError, PermissionError, OSError):
                pass
    try:
        os.remove(pidfile)
    except FileNotFoundError:
        pass


def write_pidfile(pidfile, pids):
    try:
        with open(pidfile, "w") as f:
            for pid in pids:
                f.write(f"{pid}\n")
    except OSError:
        pass


def remove_pidfile(pidfile):
    try:
        os.remove(pidfile)
    except FileNotFoundError:
        pass
