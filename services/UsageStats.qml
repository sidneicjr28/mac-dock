import Quickshell
import Quickshell.Io
import QtQuick

// How often each app was opened (counted when its first window appears, however it was launched),
// persisted to ~/.local/state/mac-dock/usage.json. Feeds the dock's "frequent apps" section.
Scope {
    id: root
    required property var tracker

    property var previousKeys: []

    // Ids by descending open count.
    readonly property var ranked: {
        const counts = adapter.counts || {}
        return Object.keys(counts).sort((a, b) => counts[b] - counts[a])
    }

    function forget(id) {
        const counts = Object.assign({}, adapter.counts)
        delete counts[id]
        adapter.counts = counts
    }

    Connections {
        target: root.tracker
        function onRunningKeysChanged() {
            const keys = root.tracker.runningKeys
            const opened = keys.filter(k => !root.previousKeys.includes(k))
            root.previousKeys = keys
            if (!opened.length) return
            const counts = Object.assign({}, adapter.counts)
            for (const k of opened) counts[k] = (counts[k] || 0) + 1
            adapter.counts = counts
        }
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/mac-dock/usage.json"
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) writeAdapter()
            else console.warn("usage.json could not be loaded:", FileViewError.toString(error))
        }

        JsonAdapter {
            id: adapter
            property var counts: ({})
        }
    }
}
