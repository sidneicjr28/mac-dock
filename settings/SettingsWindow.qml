import Quickshell
import QtQuick
import QtQuick.Controls.Fusion
import QtQuick.Layouts

// macOS System Settings layout: sidebar of pages, the selected page on the right.
FloatingWindow {
    id: win
    required property var config     // Config.values
    required property var model      // DockModel
    required property var catalog    // AppCatalog
    required property var themes     // ThemeStore
    signal restoreDefaults()

    property int current: 0
    readonly property var pages: [
        { title: "Dock", glyph: "▬", badge: "#0a84ff" },
        { title: "Appearance", glyph: "◐", badge: "#8e5cf7" },
        { title: "Themes", glyph: "✦", badge: "#ff375f" },
        { title: "Apps", glyph: "▦", badge: "#ff9f0a" },
        { title: "About", glyph: "i", badge: "#8e8e93" }
    ]

    visible: false
    title: "Dock Settings"
    implicitWidth: 760
    implicitHeight: 620
    color: Theme.window

    // Closing via the window manager may leave `visible` true, so force a hide/show cycle.
    function open() {
        visible = false
        visible = true
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 210
            color: Theme.sidebar

            ColumnLayout {
                anchors { fill: parent; margins: 10; topMargin: 14 }
                spacing: 2

                Repeater {
                    model: win.pages
                    Rectangle {
                        id: entry
                        required property var modelData
                        required property int index
                        readonly property bool selected: win.current === index
                        Layout.fillWidth: true
                        implicitHeight: 32
                        radius: 7
                        color: selected ? Theme.accent : entryHover.containsMouse ? Theme.hover : "transparent"

                        RowLayout {
                            anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                            spacing: 9
                            Rectangle {
                                implicitWidth: 22; implicitHeight: 22; radius: 6
                                color: entry.modelData.badge
                                Text {
                                    anchors.centerIn: parent
                                    text: entry.modelData.glyph
                                    color: "white"
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                }
                            }
                            Text {
                                Layout.fillWidth: true
                                text: entry.modelData.title
                                color: entry.selected ? "white" : Theme.text
                                font.pixelSize: Theme.fontSize
                            }
                        }
                        MouseArea { id: entryHover; anchors.fill: parent; hoverEnabled: true; onClicked: win.current = entry.index }
                    }
                }
                Item { Layout.fillHeight: true }
                MacButton { Layout.fillWidth: true; text: "Restore Defaults…"; onClicked: confirmReset.open() }
            }
        }
        Rectangle { Layout.fillHeight: true; implicitWidth: 1; color: Theme.divider }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Text {
                Layout.leftMargin: 24
                Layout.topMargin: 16
                Layout.bottomMargin: 8
                text: win.pages[win.current].title
                color: Theme.text
                font.pixelSize: 20
                font.weight: Font.Bold
            }

            // Not a StackLayout: it skips resizing hidden pages, so they keep a stale width.
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                DockPage { anchors.fill: parent; visible: win.current === 0; config: win.config }
                AppearancePage { anchors.fill: parent; visible: win.current === 1; config: win.config }
                ThemesPage { anchors.fill: parent; visible: win.current === 2; themes: win.themes }
                AppsPage { anchors.fill: parent; visible: win.current === 3; config: win.config; model: win.model; catalog: win.catalog }
                AboutPage { anchors.fill: parent; visible: win.current === 4 }
            }
        }
    }

    Popup {
        id: confirmReset
        anchors.centerIn: Overlay.overlay
        modal: true
        padding: 20
        width: 300
        Overlay.modal: Rectangle { color: Qt.rgba(0, 0, 0, 0.3) }
        background: Rectangle { radius: 12; color: Theme.menu; border.color: Theme.controlBorder }

        contentItem: ColumnLayout {
            spacing: 8
            Text {
                Layout.fillWidth: true
                text: "Restore default settings?"
                color: Theme.text
                font.pixelSize: Theme.fontSize
                font.weight: Font.Bold
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                Layout.fillWidth: true
                text: "All settings go back to their defaults. Your pinned apps are kept."
                color: Theme.secondary
                font.pixelSize: Theme.smallFontSize
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }
            RowLayout {
                Layout.topMargin: 8
                spacing: 8
                MacButton { Layout.fillWidth: true; text: "Cancel"; onClicked: confirmReset.close() }
                MacButton {
                    Layout.fillWidth: true
                    primary: true
                    text: "Restore"
                    onClicked: { win.restoreDefaults(); confirmReset.close() }
                }
            }
        }
    }
}
