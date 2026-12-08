import QtQuick

// Switch bound to one boolean config key.
SettingRow {
    id: row
    required property var config
    required property string key

    MacSwitch {
        checked: row.config[row.key]
        onToggled: checked => row.config[row.key] = checked
    }
}
