import Quickshell
import Quickshell.Io
import QtQuick
import "Defaults.js" as Defaults

// Installed themes (bridge/themes.py does the file work) and the active one.
// Applying a theme writes its values into the config; editing settings afterwards marks it
// modified until saved (over the theme, or as a new one) or reverted.
Scope {
    id: root
    required property var config        // Config (the service, not its values)

    readonly property string autosaveName: "Unsaved changes"
    readonly property var builtin: ({ id: "default", name: "Default", author: "Mac Dock",
                                      description: "The standard look", values: ({}), components: ({}),
                                      builtin: true })
    property var installed: []
    readonly property var all: [builtin].concat(installed)
    readonly property var active: installed.find(t => t.id === config.values.theme) ?? builtin
    // Default and the themes shipped in themes/ can't be overwritten, only saved as new ones.
    readonly property bool activeReadOnly: !!(active.builtin || active.bundled)
    property string lastError: ""
    property bool busy: false

    // The revision query makes the engine compile edited component files again instead of
    // reusing its cached copy.
    property int revision: 0
    readonly property url barSource: componentUrl(active.components.bar)
    readonly property url previewsSource: componentUrl(active.components.previews)
    function componentUrl(path) { return path ? `file://${path}?rev=${revision}` : "" }
    readonly property string themesDir: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config")
        + "/mac-dock/themes"

    // Settings changed since the active theme was applied.
    readonly property bool modified: {
        const want = Defaults.themeValues(active.values)
        const v = config.values
        return Defaults.themeKeys.some(k => {
            const a = v[k], b = want[k]
            if (typeof b === "number") return Math.abs(a - b) > 1e-6
            if (typeof b === "string") return String(a).toLowerCase() !== b.toLowerCase()
            return a !== b
        })
    }

    function reload(done) {
        run(["list"], list => {
            // List first: a deleted active theme must drop its component URLs before they re-resolve.
            root.installed = list
            root.revision++
            done?.()
        })
    }

    // For theme authors: re-read the files and apply the active theme's values again.
    function reloadAndApply() { reload(() => root.revert()) }

    // ---- preview: try a theme on the dock without committing to it ----
    // While previewing, the config holds the previewed theme; `committed` remembers what to go
    // back to: { theme, values (every theme key), modified }.
    property var committed: null
    property string previewId: ""
    readonly property bool previewing: committed !== null

    function preview(id) {
        const theme = all.find(t => t.id === id)
        if (!theme) return
        if (!previewing) {
            if (id === active.id && !modified) return
            committed = { theme: active, values: config.themeSnapshot(), modified }
        } else if (id === committed.theme.id) {
            cancelPreview()    // back to exactly what was there, unsaved tweaks included
            return
        }
        previewId = id
        config.applyTheme(theme.id, theme.values)
    }

    function cancelPreview() {
        if (!previewing) return
        const c = committed
        committed = null
        previewId = ""
        config.applyTheme(c.theme.id, c.values)
    }

    // Keeps the previewed theme. Tweaks made before previewing are saved as "Unsaved changes".
    function commitPreview() {
        if (!previewing) return
        const c = committed
        committed = null
        previewId = ""
        if (c.modified) saveSnapshot(autosaveName, autosaveId(), () => {}, c.values, c.theme)
    }

    // Forget the preview without restoring (something else rewrote the settings).
    function discardPreview() {
        committed = null
        previewId = ""
    }

    // Unsaved edits are kept as the "Unsaved changes" theme before switching away from them.
    function apply(id) {
        const theme = all.find(t => t.id === id)
        if (!theme) return
        const go = () => {
            const fresh = root.all.find(t => t.id === id) ?? theme
            root.config.applyTheme(fresh.id, fresh.values)
        }
        if (modified && id !== active.id) saveSnapshot(autosaveName, autosaveId(), go)
        else go()
    }

    function revert() { config.applyTheme(active.id, active.values) }

    function saveCurrent() {
        if (activeReadOnly) return
        saveSnapshot(active.name, active.id, () => {})
    }

    function saveAs(name) {
        name = name.trim()
        if (!name) return
        run(["save", JSON.stringify({ name, base: active.id, values: config.themeSnapshot() })], res => {
            root.config.applyTheme(res.id, root.config.themeSnapshot())
            root.reload()
        })
    }

    function remove(id) {
        run(["delete", id], () => {
            if (id === root.active.id) root.config.applyTheme("default", {})
            root.reload()
        })
    }

    function importFrom(path) {
        path = path.trim().replace(/^file:\/\//, "")
        if (path) run(["import", path], () => root.reload())
    }

    function exportTo(id, folder, done) {
        run(["export", id, folder.trim().replace(/^file:\/\//, "")], res => done(res.path))
    }

    function autosaveId() { return installed.find(t => t.name === autosaveName)?.id ?? "" }

    function saveSnapshot(name, id, done, values, baseTheme) {
        const base = baseTheme ?? active
        const req = { name, values: values ?? config.themeSnapshot() }
        if (id) req.id = id
        if (!base.builtin) req.base = base.id
        run(["save", JSON.stringify(req)], res => { root.reload(); done(res.id) })
    }

    // One themes.py run; `done` gets the parsed output on success, failures land in lastError.
    function run(args, done) {
        busy = true
        const job = jobComponent.createObject(root, { args, done })
        job.running = true
    }

    Component {
        id: jobComponent
        Process {
            id: job
            property var args: []
            property var done: null
            command: ["python3", Quickshell.shellPath("bridge/themes.py")].concat(args)
            stdout: StdioCollector { id: out }
            stderr: StdioCollector { id: err }
            onExited: code => {
                root.busy = false
                if (code === 0) {
                    root.lastError = ""
                    try { job.done?.(JSON.parse(out.text)) }
                    catch (e) { console.warn("themes.py:", args[0], "bad output:", out.text, e) }
                } else {
                    root.lastError = err.text.trim().replace(/^themes\.py: /gm, "") || `themes.py ${args[0]} failed`
                    console.warn("themes.py:", root.lastError)
                }
                job.destroy()
            }
        }
    }

    Component.onCompleted: reload()
}
