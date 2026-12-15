import Quickshell
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: page
    readonly property string version: "0.4.0"
    readonly property string author: "sidneicjr28"
    readonly property string profileUrl: "https://github.com/sidneicjr28"
    spacing: 6

    Item { Layout.fillHeight: true }
    Image {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 96
        Layout.preferredHeight: 96
        visible: status === Image.Ready
        source: Quickshell.shellPath("docs/logo.png")
        sourceSize: Qt.size(192, 192)
        smooth: true
        mipmap: true
    }
    Text {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 6
        text: "Mac Dock"
        color: Theme.text
        font.pixelSize: 22
        font.weight: Font.Bold
    }
    Text {
        Layout.alignment: Qt.AlignHCenter
        text: `Version ${page.version}`
        color: Theme.secondary
        font.pixelSize: Theme.fontSize
    }
    Text {
        Layout.alignment: Qt.AlignHCenter
        text: "A macOS-style glass dock for KDE Plasma, built with Quickshell."
        color: Theme.secondary
        font.pixelSize: Theme.fontSize
    }
    Text {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 14
        text: `Created by <b>${page.author}</b>`
        textFormat: Text.StyledText
        color: Theme.text
        font.pixelSize: Theme.fontSize
    }
    Text {
        Layout.alignment: Qt.AlignHCenter
        text: `<a href="${page.profileUrl}">${page.profileUrl.replace("https://", "")}</a>`
        textFormat: Text.StyledText
        linkColor: Theme.accent
        font.pixelSize: Theme.fontSize
        onLinkActivated: link => Qt.openUrlExternally(link)
        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }
    Item { Layout.fillHeight: true }
}
