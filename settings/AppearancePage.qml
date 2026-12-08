import QtQuick
import QtQuick.Layouts

SettingsPage {
    id: page
    required property var config     // Config.values

    SectionTitle { text: "Background"; Layout.topMargin: 4 }
    Card {
        ColorSetting { config: page.config; key: "bgColor"; label: "Color" }
        SliderSetting { config: page.config; key: "bgOpacity"; label: "Opacity"; from: 0; to: 1; stepSize: 0.05; decimals: 2 }
        SliderSetting { config: page.config; key: "rimOpacity"; label: "Border glow"; from: 0; to: 2; stepSize: 0.1; decimals: 1 }
    }

    SectionTitle { text: "Glass blur" }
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
