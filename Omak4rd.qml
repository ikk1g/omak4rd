import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Ui
import "."

// The swatch-deck wallpaper picker, as an Omarchy shell overlay.
//
// omarchy-shell mounts this file when the plugin is summoned, and calls
// open() with the payload the summon carried. It stays inside the running
// shell: no second Quickshell, no IPC socket of its own.
//
//   omarchy-shell shell summon io.github.ikk1g.omak4rd '{}'
//   omarchy-shell shell toggle io.github.ikk1g.omak4rd '{}'
//
// Choosing a card hands the file to the wallpaper command in settings.json,
// `omarchy-wallpaper-set {}` by default, which puts it up with Omarchy and
// derives a theme from its palette.
Item {
  id: root

  // A payload may ask for another source straight away: {"mode":"wallhaven"}.
  property string startMode: ""
  property bool pickerOpen: false

  // omarchy-shell calls this when the plugin is summoned.
  function open(payloadJson) {
    startMode = "";
    try {
      const payload = JSON.parse(payloadJson || "{}");
      if (payload && typeof payload.mode === "string")
        startMode = payload.mode;
    } catch (e) {
      startMode = "";
    }
    if (!pickerLoader.active)
      pickerLoader.active = true;
    pickerOpen = true;
    Qt.callLater(beginOpen);
  }

  function beginOpen() {
    if (!pickerLoader.item)
      return;
    pickerLoader.item.open();
    if (root.startMode !== "")
      pickerLoader.item.setMode(root.startMode);
  }

  function close() {
    pickerOpen = false;
  }

  // A hotkey asks the shell to hide the overlay instead of calling this.
  function onHidden() {
    root.pickerOpen = false;
    unloadTimer.start();
  }

  OverlayWindow {
    id: window

    shown: root.pickerOpen

    WlrLayershell.namespace: "omak4rd"

    Loader {
      id: pickerLoader
      anchors.fill: parent
      active: false
      focus: true
      sourceComponent: Wallpaper {}
    }
  }

  Connections {
    target: pickerLoader.item
    // Closed (once its close animation is over): stop showing the overlay,
    // and unload soon after so its pictures don't stay in memory.
    function onVisibleChanged() {
      if (!root.pickerOpen || pickerLoader.item.visible)
        return;
      root.pickerOpen = false;
      unloadTimer.start();
    }
  }

  Timer {
    id: unloadTimer
    interval: 600
    // unless it was opened again in the meantime
    onTriggered: if (!root.pickerOpen) pickerLoader.active = false
  }
}
