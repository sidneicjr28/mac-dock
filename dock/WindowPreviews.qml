import Quickshell
import QtQuick

// Popup for one app's window previews. Only the shell: placement, hover and actions. What's
// inside comes from the theme's "previews" component, or PreviewContent.qml, which gets this
// object as `previews` (contract in docs/THEMES.md) and sizes the popup by its implicit size.
// No grab: the dock opens and closes it on hover, see Dock.qml.
PopupWindow {
    id: panel
    required property var tracker
    required property var config          // Config.values
    property url customContent: ""
    property string appName: ""
    property url appIcon: ""
    property var windows: []
    property string edge: "bottom"
    property real maxWidth: 1600
    property real maxHeight: 900
    readonly property bool vertical: edge === "left" || edge === "right"
    readonly property bool hovered: hover.hovered

    signal picked()

    // ---- for content components ----
    function thumbFor(w) { return tracker.thumbs[w.uuid] ?? "" }
    function activate(w) {
        tracker.activate(w)
        picked()
    }
    function close(w) { tracker.close(w) }

    // Show at (x, y) in dock-window coordinates, opening away from the dock's screen edge.
    function show(x, y) {
        const away = { bottom: Edges.Top, top: Edges.Bottom, left: Edges.Right, right: Edges.Left }[edge]
        anchor.edges = away
        anchor.gravity = away
        anchor.rect.x = Math.round(x)
        anchor.rect.y = Math.round(y)
        visible = true
    }

    onWindowsChanged: {
        if (!visible) return
        const missing = windows.filter(w => !(w.uuid in tracker.thumbs))
        if (missing.length) tracker.requestThumbs(missing)
    }
    onVisibleChanged: if (visible) tracker.requestThumbs(windows)

    anchor.rect.width: 1
    anchor.rect.height: 1
    color: "transparent"
    implicitWidth: Math.max(1, Math.ceil(content.item?.implicitWidth ?? 1))
    implicitHeight: Math.max(1, Math.ceil(content.item?.implicitHeight ?? 1))

    Item {
        anchors.fill: parent
        HoverHandler { id: hover }

        ThemedLoader {
            id: content
            anchors.fill: parent
            builtin: Qt.resolvedUrl("PreviewContent.qml")
            custom: panel.customContent
            props: ({ previews: panel })
        }
    }
}
