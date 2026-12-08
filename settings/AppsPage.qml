import QtQuick
import QtQuick.Controls.Fusion
import QtQuick.Layouts

// Pinned list (reorder / remove / separators) and a searchable list of apps to pin.
ColumnLayout {
    id: page
    required property var config     // Config.values
    required property var model      // DockModel
    required property var catalog    // AppCatalog
    spacing: 6

    RowLayout {
        Layout.leftMargin: 20
        Layout.rightMargin: 20
        Layout.topMargin: 4
        SectionTitle { text: "Pinned apps"; Layout.topMargin: 0; Layout.fillWidth: true }
        MacButton { text: "Add Separator"; onClicked: page.model.addSeparator() }
    }

    Card {
        Layout.leftMargin: 20
        Layout.rightMargin: 20
        ListView {
            id: pinnedList
            Layout.fillWidth: true
            Layout.preferredHeight: 240
            clip: true
            model: page.config.pinned.length
            ScrollBar.vertical: ScrollBar {}

            delegate: Item {
                id: row
                required property int index
                readonly property string appId: page.config.pinned[index] ?? ""
                readonly property bool isSeparator: appId === page.model.separator
                readonly property var entry: isSeparator ? null : page.catalog.entryFor(appId)
                width: pinnedList.width
                height: 40

                Divider { visible: row.index > 0 }
                AppRow {
                    anchors { fill: parent; leftMargin: 12; rightMargin: 8 }
                    icon: row.isSeparator ? "" : page.catalog.iconFor(row.appId)
                    text: row.isSeparator ? "Separator" : (row.entry?.name ?? `${row.appId} (not installed)`)
                    textColor: row.isSeparator ? Theme.secondary : Theme.text
                    opacity: row.isSeparator || row.entry ? 1 : 0.5

                    MacIconButton { glyph: "↑"; enabled: row.index > 0; onClicked: page.model.move(row.index, row.index - 1) }
                    MacIconButton {
                        glyph: "↓"
                        enabled: row.index < page.config.pinned.length - 1
                        onClicked: page.model.move(row.index, row.index + 1)
                    }
                    MacIconButton { glyph: "✕"; onClicked: page.model.removeAt(row.index) }
                }
            }
        }
    }
    Text {
        Layout.leftMargin: 24
        Layout.rightMargin: 20
        Layout.fillWidth: true
        text: "Tip: drag icons on the Dock to reorder them, or drag one off the Dock to unpin it. Right-click for more options."
        color: Theme.secondary
        font.pixelSize: Theme.smallFontSize
        wrapMode: Text.WordWrap
    }

    SectionTitle { text: "Add app"; Layout.leftMargin: 24 }
    MacField {
        id: search
        Layout.leftMargin: 20
        Layout.rightMargin: 20
        Layout.fillWidth: true
        placeholderText: "Search applications"
    }
    Card {
        Layout.leftMargin: 20
        Layout.rightMargin: 20
        ListView {
            id: appList
            Layout.fillWidth: true
            Layout.preferredHeight: 200
            clip: true
            ScrollBar.vertical: ScrollBar {}
            model: {
                const query = search.text.toLowerCase()
                return page.catalog.launchable().filter(e =>
                    !page.model.isPinned(page.catalog.normalize(e.id))
                    && (!query || e.name.toLowerCase().includes(query)))
            }

            delegate: Item {
                id: appRow
                required property var modelData
                required property int index
                width: appList.width
                height: 34

                Rectangle { anchors { fill: parent; margins: 3 } radius: 6; color: hover.containsMouse ? Theme.hover : "transparent" }
                Divider { visible: appRow.index > 0 }
                AppRow {
                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                    iconSize: 20
                    icon: page.catalog.iconFor(appRow.modelData.id)
                    text: appRow.modelData.name
                    Text { text: "Add"; color: Theme.accent; font.pixelSize: Theme.fontSize; visible: hover.containsMouse }
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: page.model.pin(page.catalog.normalize(appRow.modelData.id))
                }
            }
        }
    }
    Item { Layout.fillHeight: true }
}
