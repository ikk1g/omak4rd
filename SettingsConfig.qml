pragma Singleton
pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Io
import QtQuick

// The picker's settings, kept in settings.json next to this config. The
// folder, command, API key and the chosen card's animation are set from the
// picker's gear; the Wallhaven filters from its chips; the live preview
// from its play button.
Singleton {
    id: root

    // Omarchy already owns the background: its shell draws it, fades between
    // wallpapers and keeps the lock screen in step. Rather than drawing a
    // second background surface over it (the two would fight, and whichever
    // mapped last would win), hand the chosen file to Omarchy and let it draw.
    //
    // omak4rd's default wallpaper command does two things: Omarchy's own
    // `theme bg set` puts the picture up, and `omarchy-wallpaper-theme`
    // derives a theme from its palette so every app recolours with it.
    // scripts/omarchy-wallpaper-set is what the picker runs, installed by
    // install.sh. Clearing the command in the settings goes back to
    // Quickshell drawing the wallpaper itself.
    readonly property string omarchyCommand: "omarchy-wallpaper-set {}"
    readonly property string omarchyDir: "~/Pictures"

    // True when this session runs Omarchy, which the default command needs.
    // OMARCHY_PATH is what Omarchy's own scripts read, so it is the reliable
    // signal: XDG_CURRENT_DESKTOP stays "Hyprland" here, not "Omarchy".
    readonly property bool omarchy: (Quickshell.env("OMARCHY_PATH") ?? "") !== ""

    // With no command chosen in the picker yet, the Omarchy chain is the
    // default. Applying the command field (even emptied) records the choice,
    // so it is not replaced afterwards.
    function adoptOmarchyDefault() {
        if (wallpaperCommandChosen)
            return;
        if (!loaded && !settingsMissing)
            return;
        if (String(wallpaperCommand ?? "").trim() !== "")
            return;
        if (!omarchy)
            return;
        wallpaperCommand = omarchyCommand;
    }

    onLoadedChanged: adoptOmarchyDefault()

    property alias wallpaperDir: settingsAdapter.wallpaperDir
    property alias wallpaperCommand: settingsAdapter.wallpaperCommand
    property alias wallpaperCommandChosen: settingsAdapter.wallpaperCommandChosen
    property alias wallpaperLivePreview: settingsAdapter.wallpaperLivePreview
    property alias wallpaperAnimateChoice: settingsAdapter.wallpaperAnimateChoice
    property alias wallpaperScheme: settingsAdapter.wallpaperScheme
    property alias wallhavenApiKey: settingsAdapter.wallhavenApiKey
    property alias wallhavenCategories: settingsAdapter.wallhavenCategories
    property alias wallhavenPurity: settingsAdapter.wallhavenPurity
    property alias wallhavenSorting: settingsAdapter.wallhavenSorting
    property alias wallhavenOrder: settingsAdapter.wallhavenOrder
    property alias wallhavenTopRange: settingsAdapter.wallhavenTopRange
    property alias wallhavenAtleast: settingsAdapter.wallhavenAtleast
    property alias wallhavenRatios: settingsAdapter.wallhavenRatios

    // True once settings.json has been read; until then the properties above
    // hold their defaults.
    // A plugin's own directory is read-only code, so its state lives with the
    // rest of omarchy's, under ~/.local/state.
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/omarchy/omak4rd"
    readonly property bool loaded: settingsFile.loaded
    // True when there's no settings.json yet, so a default command may be
    // chosen before the file is written.
    property bool settingsMissing: false

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.stateDir])

    Timer {
        id: writeTimer
        interval: 100
        onTriggered: settingsFile.writeAdapter()
    }

    Timer {
        id: reloadTimer
        interval: 100
        onTriggered: settingsFile.reload()
    }

    FileView {
        id: settingsFile
        path: root.stateDir + "/settings.json"
        watchChanges: true
        onFileChanged: reloadTimer.restart()
        onAdapterUpdated: writeTimer.restart()
        onLoadFailed: error => {
            if (error == FileViewError.FileNotFound) {
                root.settingsMissing = true;
                writeTimer.restart();
            }
        }

        adapter: JsonAdapter {
            id: settingsAdapter
            property string wallpaperDir: root.omarchy ? root.omarchyDir : "~/Pictures/wallpapers"
            // "" = Quickshell draws the wallpaper; else e.g. "swww img {}"
            property string wallpaperCommand: root.omarchy ? root.omarchyCommand : ""
            // Set when the command field was applied, even emptied: the
            // user's choice, so the default hand-off stops replacing it.
            property bool wallpaperCommandChosen: false
            // Videos and animated pictures play in the preview
            property bool wallpaperLivePreview: false
            // The card set grows into the wallpaper (false: set straight
            // away, the deck stays open)
            property bool wallpaperAnimateChoice: true
            // Kept for compatibility with an upstream settings.json. omak4rd
            // derives its palette with matugen from the wallpaper itself, so
            // there is no scheme menu to fill this in.
            property string wallpaperScheme: ""
            property string wallhavenApiKey: ""
            property string wallhavenCategories: "111"
            property string wallhavenPurity: "100"
            property string wallhavenSorting: "toplist"
            property string wallhavenOrder: "desc"
            property string wallhavenTopRange: "1M"
            property string wallhavenAtleast: ""
            property string wallhavenRatios: ""
        }
    }
}
