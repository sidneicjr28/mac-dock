import QtQuick
import QtQuick.Layouts

// Preset swatches plus a hex field, bound to one "#rrggbb" config key.
SettingRow {
    id: row
    required property var config
    required property string key
    property var presets: ["#000000", "#1d1d1f", "#ffffff", "#3a3a5c", "#0a3d62", "#4a1c40"]
    readonly property string current: String(config[key]).toLowerCase()

    Repeater {
        model: row.presets
        Rectangle {
            required property string modelData
            readonly property bool selected: row.current === modelData
            implicitWidth: 22; implicitHeight: 22; radius: 11
            color: "transparent"
            border.width: selected ? 2 : 0
            border.color: Theme.accent
            Rectangle {
                anchors.centerIn: parent
                width: 16; height: 16; radius: 8
                color: parent.modelData
                border.color: Theme.controlBorder
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: row.config[row.key] = parent.modelData }
        }
    }
    MacField {
        Layout.preferredWidth: 84
        text: row.config[row.key]
        validator: RegularExpressionValidator { regularExpression: /#[0-9a-fA-F]{6}/ }
        onEditingFinished: if (acceptableInput) row.config[row.key] = text
    }
}
