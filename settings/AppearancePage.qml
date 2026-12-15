import QtQuick
import QtQuick.Layouts

SettingsPage {
    id: page
    required property var config     // Config.values

    SectionTitle { text: "Glass"; Layout.topMargin: 4 }
    Card {
        ChoiceSetting {
            config: page.config; key: "glassStyle"; label: "Style"; segmented: true
            options: [{ text: "Liquid", value: "liquid" }, { text: "Classic", value: "classic" }]
            hint: "Liquid adds light-catching edges and depth on top of the blur"
        }
        SliderSetting { config: page.config; key: "rimOpacity"; label: "Glass intensity"; from: 0; to: 2; stepSize: 0.1; decimals: 1 }
    }

    SectionTitle { text: "Background" }
    Card {
        ColorSetting { config: page.config; key: "bgColor"; label: "Color" }
        SliderSetting { config: page.config; key: "bgOpacity"; label: "Opacity"; from: 0; to: 1; stepSize: 0.05; decimals: 2 }
        ColorSetting {
            config: page.config; key: "dotColor"; label: "Open app indicator"
            presets: ["#ffffff", "#0a84ff", "#30d158", "#ff9f0a", "#ff375f", "#bf5af2"]
        }
    }

    SectionTitle { text: "Window previews" }
    Card {
        ChoiceSetting {
            config: page.config; key: "previewLayout"; label: "Layout"
            options: [
                { text: "Along the Dock", value: "auto" },
                { text: "Horizontal row", value: "row" },
                { text: "Vertical column", value: "column" },
                { text: "Grid", value: "grid" },
                { text: "List", value: "list" }
            ]
        }
        SliderSetting {
            config: page.config; key: "previewColumns"; label: "Grid columns"; from: 2; to: 6; stepSize: 1
            enabled: page.config.previewLayout === "grid"
        }
        SliderSetting { config: page.config; key: "previewCardWidth"; label: "Preview width"; from: 120; to: 400; stepSize: 10 }
        SliderSetting {
            config: page.config; key: "previewCardHeight"; label: "Preview height"; from: 90; to: 300; stepSize: 10
            enabled: page.config.previewLayout !== "list"
        }
        SliderSetting { config: page.config; key: "previewRadius"; label: "Corner radius"; from: 0; to: 30; stepSize: 1 }
        ColorSetting {
            config: page.config; key: "previewBgColor"; label: "Background"
            presets: ["#1f1f24", "#000000", "#f2f2f7", "#2c2c3e", "#0a3d62", "#4a1c40"]
        }
        SliderSetting { config: page.config; key: "previewBgOpacity"; label: "Background opacity"; from: 0.2; to: 1; stepSize: 0.05; decimals: 2 }
        ColorSetting {
            config: page.config; key: "previewTextColor"; label: "Text"
            presets: ["#f2f2f2", "#ffffff", "#1d1d1f", "#98989d"]
        }
        SwitchSetting { config: page.config; key: "previewShowHeader"; label: "Show app name" }
        SwitchSetting { config: page.config; key: "previewShowTitles"; label: "Show window titles" }
    }

    SectionTitle { text: "Blur source" }
    Card {
        SwitchSetting {
            config: page.config; key: "blur"; label: "Blur behind the Dock"
            hint: "Uses the Glass effect if installed, otherwise KDE's built-in Blur (Desktop Effects)"
        }
        SliderSetting {
            config: page.config; key: "blurStrength"; label: "Blur strength"; from: 1; to: 15; stepSize: 1
            hint: "Glass effect only"
            enabled: page.config.blur
        }
    }
}
