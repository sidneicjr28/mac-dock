import Quickshell
import QtQuick

// Hover previews of one app's windows: a card per window (snapshot, or the app icon when it
// can't be captured, e.g. minimized). Click a card to focus it, × to close it.
// No grab: the dock opens and closes it on hover, see Dock.qml.
PopupWindow {
    id: panel
    required property var tracker
    property string appName: ""
    property url appIcon: ""
    property var windows: []
    property string edge: "bottom"
    property real maxLength: 1200          // room along the dock's edge
    readonly property bool hovered: hover.hovered
    readonly property bool vertical: edge === "left" || edge === "right"

    signal picked()

    readonly property real cardW: 220
    readonly property real cardH: 170
    readonly property real gap: 8
    readonly property real pad: 10
    readonly property real header: 26
    // Shrink the cards when many windows wouldn't fit along the edge.
    readonly property real fit: {
        const n = Math.max(1, windows.length)
        const each = vertical ? cardH : cardW
        return Math.min(1, (maxLength - 2 * pad - (n - 1) * gap) / (n * each))
    }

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
    implicitWidth: Math.ceil(frame.width)
    implicitHeight: Math.ceil(frame.height)

    Rectangle {
        id: frame
        width: cards.width + 2 * panel.pad
        height: cards.height + 2 * panel.pad + panel.header
        radius: 14
        color: Qt.rgba(0.12, 0.12, 0.14, 0.92)
        border.color: Qt.rgba(1, 1, 1, 0.18)

        HoverHandler { id: hover }

        Text {
            x: panel.pad + 2
            width: parent.width - 2 * x
            height: panel.header + panel.pad
            verticalAlignment: Text.AlignVCenter
            text: panel.appName
            elide: Text.ElideRight
            color: "#f2f2f2"
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        Grid {
            id: cards
            x: panel.pad
            y: panel.pad + panel.header
            spacing: panel.gap
            flow: panel.vertical ? Grid.TopToBottom : Grid.LeftToRight
            rows: panel.vertical ? panel.windows.length : 1
            columns: panel.vertical ? 1 : panel.windows.length

            Repeater {
                model: panel.windows
                Rectangle {
                    id: card
                    required property var modelData
                    readonly property string thumb: panel.tracker.thumbs[modelData.uuid] ?? ""
                    width: panel.cardW * panel.fit
                    height: panel.cardH * panel.fit
                    radius: 9
                    color: cardHover.hovered ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.05)
                    border.color: modelData.active ? Qt.rgba(1, 1, 1, 0.35) : "transparent"

                    HoverHandler { id: cardHover }
                    TapHandler {
                        onTapped: {
                            panel.tracker.activate(card.modelData)
                            panel.picked()
                        }
                    }

                    Item {
                        id: shot
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6 }
                        height: parent.height - 32

                        Image {
                            id: image
                            anchors.fill: parent
                            visible: status === Image.Ready
                            source: card.thumb
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            cache: false
                            smooth: true
                            mipmap: true
                        }
                        Image {
                            anchors.centerIn: parent
                            visible: !image.visible
                            width: Math.min(parent.width, parent.height) * 0.5
                            height: width
                            source: panel.appIcon
                            sourceSize: Qt.size(128, 128)
                            opacity: card.modelData.minimized ? 0.55 : 0.8
                            smooth: true
                        }
                    }

                    Text {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 8 }
                        height: 18
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                        text: card.modelData.title || panel.appName
                        elide: Text.ElideRight
                        color: card.modelData.minimized ? "#a0a0a5" : "#f2f2f2"
                        font.pixelSize: 11
                    }

                    Rectangle {
                        visible: cardHover.hovered
                        anchors { top: parent.top; right: parent.right; margins: 4 }
                        width: 20; height: 20; radius: 10
                        color: closeHover.hovered ? "#ff5f57" : Qt.rgba(0.25, 0.25, 0.28, 0.95)
                        border.color: Qt.rgba(1, 1, 1, 0.25)

                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            color: "white"
                            font.pixelSize: 14
                        }
                        HoverHandler { id: closeHover }
                        // MouseArea, not TapHandler: it takes the press, so the card's tap doesn't fire too.
                        MouseArea { anchors.fill: parent; onClicked: panel.tracker.close(card.modelData) }
                    }
                }
            }
        }
    }
}
