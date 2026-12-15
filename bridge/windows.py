#!/usr/bin/env python3
"""Bridge KWin's org_kde_plasma_window_management protocol to the dock.

KWin does not implement wlr-foreign-toplevel-management, so Quickshell's ToplevelManager is
empty there. This helper speaks Plasma's protocol instead:

  stdout: a JSON array of windows after every change
          [{"uuid", "appId", "title", "pid", "active", "minimized"}, ...]
          {"thumb": uuid, "path": png or "", "ok": bool} after each "thumb" command
  stdin:  one command per line: "activate <uuid>" | "minimize <uuid>" | "close <uuid>"
          | "thumb <uuid>" (a scaled PNG snapshot through KWin's ScreenShot2 D-Bus service)
"""
import json
import os
import queue
import selectors
import signal
import sys
import threading

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pywayland.client import Display  # noqa: E402
from pwm_proto import OrgKdePlasmaWindowManagement  # noqa: E402

ACTIVE, MINIMIZED, SKIP_TASKBAR = 0x1, 0x2, 0x1000
MAX_PROTOCOL_VERSION = 16
THUMB_SIZE = (480, 320)   # 2x the preview card, for HiDPI
THUMB_DIR = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "mac-dock", "thumbs")
QIMAGE_RGBA8888_PREMULTIPLIED = 18

_stdout_lock = threading.Lock()


def emit(obj):
    with _stdout_lock:
        sys.stdout.write(json.dumps(obj) + "\n")
        sys.stdout.flush()


class Thumbnailer:
    """Captures windows off the Wayland thread: the D-Bus call blocks until KWin renders."""

    def __init__(self):
        self.jobs = queue.Queue()
        self.bus = None
        threading.Thread(target=self._work, daemon=True).start()

    def request(self, uuid):
        self.jobs.put(uuid)

    @staticmethod
    def path_for(uuid):
        return os.path.join(THUMB_DIR, uuid.strip("{}") + ".png")

    def _work(self):
        while True:
            uuid = self.jobs.get()
            try:
                path = self._capture(uuid)
                emit({"thumb": uuid, "path": path, "ok": True})
            except Exception as error:
                print(f"windows.py: thumbnail of {uuid} failed: {error}", file=sys.stderr)
                emit({"thumb": uuid, "path": "", "ok": False})

    def _capture(self, uuid):
        import dbus
        import gi
        gi.require_version("GdkPixbuf", "2.0")
        from gi.repository import GdkPixbuf, GLib

        if self.bus is None:
            self.bus = dbus.SessionBus()
        shot = self.bus.get_object("org.kde.KWin", "/org/kde/KWin/ScreenShot2")
        read_end, write_end = os.pipe()
        try:
            meta = shot.CaptureWindow(uuid, {"include-decoration": True}, dbus.types.UnixFd(write_end),
                                      dbus_interface="org.kde.KWin.ScreenShot2", timeout=5)
        finally:
            os.close(write_end)
        with os.fdopen(read_end, "rb") as pipe:
            data = pipe.read()
        width, height, stride = int(meta["width"]), int(meta["height"]), int(meta["stride"])
        if meta.get("type") != "raw" or int(meta["format"]) != QIMAGE_RGBA8888_PREMULTIPLIED:
            raise ValueError(f"unexpected image {dict(meta)}")
        if len(data) < stride * height:
            raise ValueError(f"short image: {len(data)} bytes for {width}x{height}")
        full = GdkPixbuf.Pixbuf.new_from_bytes(GLib.Bytes.new(data), GdkPixbuf.Colorspace.RGB,
                                               True, 8, width, height, stride)
        scale = min(THUMB_SIZE[0] / width, THUMB_SIZE[1] / height, 1)
        thumb = full.scale_simple(max(1, round(width * scale)), max(1, round(height * scale)),
                                  GdkPixbuf.InterpType.BILINEAR)
        os.makedirs(THUMB_DIR, exist_ok=True)
        path = self.path_for(uuid)
        thumb.savev(path + ".tmp", "png", [], [])
        os.replace(path + ".tmp", path)
        return path


class Window:
    def __init__(self, uuid, proxy, on_change):
        self.uuid, self.proxy = uuid, proxy
        self.app_id = self.title = ""
        self.state = self.pid = 0
        self.ready = False
        self._on_change = on_change

    def set(self, attr, value):
        setattr(self, attr, value)
        self._on_change()

    @property
    def listed(self):
        return self.ready and not self.state & SKIP_TASKBAR

    def to_json(self):
        return {"uuid": self.uuid, "appId": self.app_id, "title": self.title, "pid": self.pid,
                "active": bool(self.state & ACTIVE), "minimized": bool(self.state & MINIMIZED)}


class WindowBridge:
    def __init__(self):
        self.display = Display()
        self.display.connect()
        self.windows = {}
        self.dirty = False
        self.manager = None
        self.thumbnailer = Thumbnailer()
        self._bind_manager()

    def _bind_manager(self):
        found = {}

        def on_global(registry, name, interface, version):
            if interface == "org_kde_plasma_window_management":
                found["manager"] = registry.bind(name, OrgKdePlasmaWindowManagement,
                                                 min(version, MAX_PROTOCOL_VERSION))

        registry = self.display.get_registry()
        registry.dispatcher["global"] = on_global
        self.display.roundtrip()
        if "manager" not in found:
            sys.exit("windows.py: compositor does not offer org_kde_plasma_window_management")
        # Assign before the roundtrip: it delivers the existing windows, which use self.manager.
        self.manager = found["manager"]
        self.manager.dispatcher["window_with_uuid"] = lambda _m, _id, uuid: self._track(uuid)
        self.display.roundtrip()

    def _mark_dirty(self):
        self.dirty = True

    def _track(self, uuid):
        proxy = self.manager.get_window_by_uuid(uuid)
        window = Window(uuid, proxy, self._mark_dirty)
        self.windows[uuid] = window
        for event, attr in (("app_id_changed", "app_id"), ("title_changed", "title"),
                            ("state_changed", "state"), ("pid_changed", "pid")):
            proxy.dispatcher[event] = lambda _p, value, attr=attr: window.set(attr, value)
        proxy.dispatcher["initial_state"] = lambda _p: window.set("ready", True)
        proxy.dispatcher["unmapped"] = lambda _p: self._forget(uuid)

    def _forget(self, uuid):
        window = self.windows.pop(uuid, None)
        self._mark_dirty()
        try:
            os.remove(Thumbnailer.path_for(uuid))
        except FileNotFoundError:
            pass
        if window is None:
            return
        try:
            window.proxy.destroy()
        except Exception as error:
            print(f"windows.py: destroying {uuid} failed: {error}", file=sys.stderr)

    def publish(self):
        self.dirty = False
        emit([w.to_json() for w in self.windows.values() if w.listed])

    def handle_command(self, line):
        parts = line.split()
        if len(parts) != 2 or parts[1] not in self.windows:
            print(f"windows.py: ignoring command {line!r}", file=sys.stderr)
            return
        action, window = parts[0], self.windows[parts[1]]
        proxy = window.proxy
        if action == "thumb":
            # Minimized windows aren't rendered, so there is nothing to capture.
            if window.state & MINIMIZED:
                emit({"thumb": window.uuid, "path": "", "ok": False})
            else:
                self.thumbnailer.request(window.uuid)
        elif action == "activate":
            proxy.set_state(ACTIVE | MINIMIZED, ACTIVE)
        elif action == "minimize":
            proxy.set_state(MINIMIZED, MINIMIZED)
        elif action == "close":
            proxy.close()
        else:
            print(f"windows.py: unknown action {action!r}", file=sys.stderr)

    def run(self):
        selector = selectors.DefaultSelector()
        selector.register(self.display.get_fd(), selectors.EVENT_READ, "wayland")
        stdin = sys.stdin.fileno()
        selector.register(stdin, selectors.EVENT_READ, "stdin")
        # Raw reads: a buffered readline() would swallow queued commands the selector then never reports.
        pending = b""
        self.publish()
        while True:
            self.display.dispatch(block=False)
            self.display.flush()
            if self.dirty:
                self.publish()
            for key, _ in selector.select():
                if key.data == "wayland":
                    self.display.dispatch(block=True)
                    continue
                chunk = os.read(stdin, 4096)
                if not chunk:
                    exit_now()
                *lines, pending = (pending + chunk).split(b"\n")
                for line in lines:
                    if line.strip():
                        self.handle_command(line.decode(errors="replace").strip())


def exit_now(*_):
    # libwayland segfaults tearing down live proxies at interpreter exit; skip teardown.
    os._exit(0)


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, exit_now)
    WindowBridge().run()
