import Quickshell
import Quickshell.Io
import QtQuick

// Open windows, via bridge/windows.py (KWin has no wlr-foreign-toplevel; this uses
// org_kde_plasma_window_management). Window objects: { uuid, appId, title, pid, active, minimized }.
Scope {
    id: root
    required property var catalog

    property var windows: []

    // The dock's own settings window, which Quickshell gives the generic app_id "org.quickshell".
    function keyOf(w) {
        return w.appId === "org.quickshell" && w.title === "Dock Settings" ? catalog.selfId : catalog.keyForAppId(w.appId)
    }

    readonly property var runningKeys: {
        const keys = []
        for (const w of windows) {
            const key = keyOf(w)
            if (key && !keys.includes(key)) keys.push(key)
        }
        return keys
    }

    function windowsOf(key) { return windows.filter(w => keyOf(w) === key) }

    function activate(w) { bridge.write(`activate ${w.uuid}\n`) }
    function minimize(w) { bridge.write(`minimize ${w.uuid}\n`) }
    function close(w) { bridge.write(`close ${w.uuid}\n`) }

    // macOS-like click: raise the app, cycle through its windows, or minimize its only window.
    function focusOrCycle(appWindows) {
        if (!appWindows.length) return
        const i = appWindows.findIndex(w => w.active)
        if (i < 0) activate(appWindows[appWindows.length - 1])
        else if (appWindows.length > 1) activate(appWindows[(i + 1) % appWindows.length])
        else minimize(appWindows[i])
    }

    SupervisedProcess {
        id: bridge
        name: "windows.py"
        command: ["python3", Quickshell.shellPath("bridge/windows.py")]
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => {
                try { root.windows = JSON.parse(line) }
                catch (e) { console.warn("windows.py sent invalid JSON:", line, e) }
            }
        }
        onStderrLine: line => console.warn("windows.py:", line)
    }
}
