import QtQuick
import QtQuick.Layouts

// Choice bound to one config key: a segmented control, or a pop-up button for long lists.
// options: [{ text, value }].
SettingRow {
    id: row
    required property var config
    required property string key
    property var options: []
    property bool segmented: false

    MacSegmented {
        visible: row.segmented
        options: row.options
        value: row.config[row.key]
        onActivated: value => row.config[row.key] = value
    }
    MacPopup {
        visible: !row.segmented
        Layout.preferredWidth: 220
        model: row.options
        currentIndex: Math.max(0, row.options.findIndex(o => o.value === row.config[row.key]))
        onActivated: row.config[row.key] = currentValue
    }
}
