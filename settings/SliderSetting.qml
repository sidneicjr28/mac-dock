import QtQuick
import QtQuick.Controls.Fusion
import QtQuick.Layouts

// Slider bound to one numeric config key.
SettingRow {
    id: row
    required property var config
    required property string key
    property alias from: slider.from
    property alias to: slider.to
    property alias stepSize: slider.stepSize
    property int decimals: 0
    stretch: true

    Slider {
        id: slider
        Layout.fillWidth: true
        snapMode: Slider.SnapAlways
        value: row.config[row.key]
        onMoved: row.config[row.key] = value

        background: Item {
            x: slider.leftPadding
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: slider.availableWidth
            height: 4
            implicitWidth: 160
            implicitHeight: 4
            Rectangle { anchors.fill: parent; radius: 2; color: Theme.track }
            Rectangle { width: slider.visualPosition * parent.width; height: parent.height; radius: 2; color: Theme.accent }
        }
        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: 18; height: 18; radius: 9
            color: slider.pressed ? "#e8e8e8" : "white"
            border.color: Qt.rgba(0, 0, 0, 0.2)
        }
    }
    Text {
        text: slider.value.toFixed(row.decimals)
        color: Theme.secondary
        font.pixelSize: Theme.fontSize
        font.features: { "tnum": 1 }
        Layout.preferredWidth: 34
        horizontalAlignment: Text.AlignRight
    }
}
