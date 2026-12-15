import QtQuick

// Loads a theme's component with `props` as its initial (required) properties, or the built-in
// one when the theme has none or its file fails to load.
Loader {
    id: loader
    property url custom: ""
    required property url builtin
    property var props: ({})

    function load() { setSource(custom.toString() ? custom : builtin, props) }
    onCustomChanged: load()
    Component.onCompleted: load()
    onStatusChanged: {
        if (status !== Loader.Error || source === builtin) return
        console.warn("theme component failed to load, using the built-in one:", source)
        setSource(builtin, props)
    }
}
