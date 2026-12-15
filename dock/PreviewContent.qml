import QtQuick

// Built-in window preview layouts, picked by the previewLayout setting:
//   auto (a row beside a horizontal dock, a column beside a vertical one), row, column,
//   grid (previewColumns wide) and list (compact rows: small snapshot and title).
// A theme's "previews" component replaces this file; it is also its reference implementation.
Rectangle {
    id: root
    required property var previews        // WindowPreviews: windows, config, thumbFor(), activate(), close()…

    readonly property var config: previews.config
    readonly property var windows: previews.windows
    readonly property int count: Math.max(1, windows.length)
    readonly property string layout: {
        const l = config.previewLayout
        if (l === "auto") return previews.vertical ? "column" : "row"
        return ["row", "column", "grid", "list"].includes(l) ? l : "row"
    }
    readonly property bool listMode: layout === "list"
    readonly property int columns: layout === "row" ? count
        : layout === "grid" ? Math.max(1, Math.min(count, config.previewColumns)) : 1
    readonly property int rows: Math.ceil(count / columns)

    readonly property real gap: 8
    readonly property real pad: 10
    readonly property real header: config.previewShowHeader ? 26 : 0
    readonly property real baseW: listMode ? config.previewCardWidth * 1.3 : config.previewCardWidth
    readonly property real baseH: listMode ? 64 : config.previewCardHeight
    // Shrink the cards rather than run off the screen.
    readonly property real fit: Math.min(1,
        (previews.maxWidth - 2 * pad - (columns - 1) * gap) / (columns * baseW),
        (previews.maxHeight - 2 * pad - header - (rows - 1) * gap) / (rows * baseH))
    readonly property color textColor: config.previewTextColor

    implicitWidth: grid.width + 2 * pad
    implicitHeight: grid.height + 2 * pad + header
    radius: config.previewRadius
    color: {
        const c = Qt.color(config.previewBgColor)
        return Qt.rgba(c.r, c.g, c.b, config.previewBgOpacity)
    }
    border.color: Qt.rgba(1, 1, 1, 0.18)

    Text {
        visible: root.config.previewShowHeader
        x: root.pad + 2
        width: parent.width - 2 * x
        height: root.header + root.pad
        verticalAlignment: Text.AlignVCenter
        text: root.previews.appName
        elide: Text.ElideRight
        color: root.textColor
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    Grid {
        id: grid
        x: root.pad
        y: root.pad + root.header
        spacing: root.gap
        columns: root.columns

        Repeater {
            model: root.windows
            Rectangle {
                id: card
                required property var modelData
                readonly property string thumb: root.previews.thumbFor(modelData)
                readonly property bool showTitle: root.config.previewShowTitles || root.listMode
                width: root.baseW * root.fit
                height: root.baseH * root.fit
                radius: Math.max(4, root.config.previewRadius - 5)
                color: cardHover.hovered ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.05)
                border.color: modelData.active ? Qt.rgba(1, 1, 1, 0.35) : "transparent"

                HoverHandler { id: cardHover }
                TapHandler { onTapped: root.previews.activate(card.modelData) }

                Item {
                    id: shot
                    x: 6
                    y: 6
                    width: root.listMode ? (parent.height - 12) * 1.6 : parent.width - 12
                    height: root.listMode || !card.showTitle ? parent.height - 12 : parent.height - 32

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
                        width: Math.min(parent.width, parent.height) * 0.6
                        height: width
                        source: root.previews.appIcon
                        sourceSize: Qt.size(128, 128)
                        opacity: card.modelData.minimized ? 0.55 : 0.8
                        smooth: true
                    }
                }

                Text {
                    visible: card.showTitle
                    x: root.listMode ? shot.x + shot.width + 10 : 8
                    width: parent.width - x - (root.listMode ? 30 : 8)
                    y: root.listMode ? 0 : parent.height - height - 7
                    height: root.listMode ? parent.height : 18
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: root.listMode ? Text.AlignLeft : Text.AlignHCenter
                    text: card.modelData.title || root.previews.appName
                    elide: Text.ElideRight
                    color: root.textColor
                    opacity: card.modelData.minimized ? 0.6 : 1
                    font.pixelSize: root.listMode ? 12 : 11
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
                    MouseArea { anchors.fill: parent; onClicked: root.previews.close(card.modelData) }
                }
            }
        }
    }
}
