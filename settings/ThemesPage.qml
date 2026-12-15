import Quickshell
import QtQuick
import QtQuick.Layouts

// Themes: switch, save the current look (over the theme or as a new one), revert, import, delete.
SettingsPage {
    id: page
    required property var themes     // ThemeStore
    readonly property var active: themes.active

    SectionTitle { text: "Current theme"; Layout.topMargin: 4 }
    Card {
        SettingRow {
            label: page.active.name + (page.themes.modified ? " — modified" : "")
            hint: page.themes.modified
                ? "Your settings differ from this theme. Save them, or revert to the theme."
                : page.active.description || "Settings match this theme."
            MacButton {
                text: "Revert"
                enabled: page.themes.modified
                onClicked: page.themes.revert()
            }
            MacButton {
                text: "Save"
                primary: true
                visible: !page.themes.activeReadOnly
                enabled: page.themes.modified && !page.themes.busy
                onClicked: page.themes.saveCurrent()
            }
        }
        SettingRow {
            label: "Save as new theme"
            hint: "Keeps the current look under a new name; the theme it came from stays as it was"
            MacField {
                id: newName
                Layout.preferredWidth: 160
                placeholderText: "Theme name"
                onAccepted: saveAs.clicked()
            }
            MacButton {
                id: saveAs
                text: "Save"
                enabled: newName.text.trim() !== "" && !page.themes.busy
                onClicked: {
                    page.themes.saveAs(newName.text)
                    newName.text = ""
                }
            }
        }
    }

    SectionTitle { text: "Themes" }
    Card {
        Repeater {
            model: page.themes.all
            SettingRow {
                id: row
                required property var modelData
                readonly property bool current: modelData.id === page.active.id
                label: modelData.name
                hint: [modelData.author && `by ${modelData.author}`, modelData.description,
                       Object.keys(modelData.components ?? {}).length ? "custom layout" : ""]
                      .filter(Boolean).join(" · ")

                Text {
                    visible: row.current
                    text: "✓ In use"
                    color: Theme.accent
                    font.pixelSize: Theme.smallFontSize
                }
                MacButton {
                    visible: !row.current || page.themes.modified
                    text: row.current ? "Reapply" : "Apply"
                    enabled: !page.themes.busy
                    onClicked: row.current ? page.themes.revert() : page.themes.apply(row.modelData.id)
                }
                MacIconButton {
                    visible: !row.modelData.builtin
                    glyph: "⇪"
                    onClicked: page.themes.exportTo(row.modelData.id, Quickshell.env("HOME"),
                                                    path => page.status = `Exported to ${path}`)
                }
                MacIconButton {
                    visible: !row.modelData.builtin && !row.modelData.bundled
                    glyph: "✕"
                    onClicked: page.themes.remove(row.modelData.id)
                }
            }
        }
    }
    Text {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        text: "Default always restores the standard look. When you switch themes with unsaved changes, "
            + `they're kept as "${page.themes.autosaveName}".`
        color: Theme.secondary
        font.pixelSize: Theme.smallFontSize
        wrapMode: Text.WordWrap
    }

    property string status: ""

    SectionTitle { text: "Install" }
    Card {
        SettingRow {
            label: "Import theme"
            hint: "A theme.json file, or a folder holding one"
            MacField {
                id: importPath
                Layout.preferredWidth: 220
                placeholderText: "~/Downloads/my-theme"
                onAccepted: importButton.clicked()
            }
            MacButton {
                id: importButton
                text: "Import"
                enabled: importPath.text.trim() !== "" && !page.themes.busy
                onClicked: {
                    page.themes.importFrom(importPath.text.replace(/^~/, Quickshell.env("HOME")))
                    importPath.text = ""
                }
            }
        }
        SettingRow {
            label: "Themes folder"
            hint: "Theme authors: see docs/THEMES.md. After editing a theme there, run\nqs -p <dock folder> ipc call dock reloadTheme"
            MacButton { text: "Open"; onClicked: Qt.openUrlExternally("file://" + page.themes.themesDir) }
            MacButton { text: "Reload"; onClicked: page.themes.reload() }
        }
    }
    Text {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        visible: text !== ""
        text: page.themes.lastError || page.status
        color: page.themes.lastError ? "#ff453a" : Theme.secondary
        font.pixelSize: Theme.smallFontSize
        wrapMode: Text.WordWrap
    }
}
