// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.layershell as LayerShell
import org.kde.taskmanager as TaskManager

// One see-through window along the whole bottom edge. Only the bar, or the strip it leaves behind, takes the mouse.
Window {
    id: bar

    required property var modelData // the monitor, a QScreen
    required property var tasks
    required property var settings
    required property bool introduced // false for the first bars after login; not for a monitor plugged in later
    signal introductionDone()

    readonly property int barHeight: 52
    readonly property int launcherWidth: 54
    readonly property int listWidth: 46
    readonly property int stripHeight: 5
    readonly property int edge: 12
    property int launchers: 0
    property int windows: 0
    readonly property real taskWidth: windows ? Math.max(16, Math.min(212, Math.floor((width - 2 * edge - listWidth - launchers * launcherWidth) / windows))) : 0
    readonly property real barX: body.x

    property bool menuOpen: false
    property real dragX: -1
    readonly property Item dragTarget: dragX >= 0 && revealed ? row.childAt(dragX - body.x - row.x, 10) : null
    onDragTargetChanged: raise.restart()
    property bool revealed: false
    onWantedChanged: if (wanted) introductionDone()
    readonly property bool wanted: !settings.autoHide || hover.hovered || dragX >= 0 || menuOpen

    width: modelData.geometry.width
    height: barHeight
    visible: false // until showOn
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
    title: "PeekBar"

    LayerShell.Window.scope: "peekbar"
    LayerShell.Window.screen: modelData
    LayerShell.Window.layer: LayerShell.Window.LayerTop
    LayerShell.Window.anchors: LayerShell.Window.AnchorBottom | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
    LayerShell.Window.exclusionZone: settings.autoHide ? 0 : barHeight

    function count() {
        let l = 0
        for (let i = 0; i < tasks.count; ++i)
            if (tasks.data(tasks.makeModelIndex(i), TaskManager.AbstractTasksModel.IsLauncher))
                ++l
        launchers = l
        windows = tasks.count - l
    }
    function popup(item, entries) {
        menuOpen = true
        Shell.popup(item, entries, () => menuOpen = false)
    }
    function showList() {
        const Role = TaskManager.AbstractTasksModel
        const entries = []
        for (let i = 0; i < tasks.count; ++i) {
            const index = tasks.makeModelIndex(i)
            if (!tasks.data(index, Role.IsWindow))
                continue
            const task = tasks.makePersistentModelIndex(i)
            entries.push({ text: tasks.data(index, Qt.DisplayRole), icon: tasks.data(index, Qt.DecorationRole), run: () => tasks.requestActivate(task) })
        }
        if (entries.length)
            entries.push({})
        entries.push({ text: qsTr("Hide Automatically"), checked: settings.autoHide, run: () => settings.autoHide = !settings.autoHide })
        entries.push({ text: qsTr("Only This Virtual Desktop"), checked: settings.currentDesktopOnly, run: () => settings.currentDesktopOnly = !settings.currentDesktopOnly })
        entries.push({ text: qsTr("Quit PeekBar"), icon: "application-exit", run: () => Qt.quit() })
        popup(listButton, entries)
    }

    Component.onCompleted: {
        count()
        revealed = wanted || !introduced
        Shell.setInputArea(bar, inputArea)
        Shell.showOn(bar, modelData)
    }
    // The reserved space only reaches KWin together with a new frame.
    LayerShell.Window.onExclusionZoneChanged: update()
    Connections {
        target: bar.tasks
        function onCountChanged() { bar.count() }
        function onDataChanged() { bar.count() } // a starting program can turn into its window in place
    }
    Connections {
        target: Shell
        function onDragMoved(window, x) {
            if (window === bar)
                bar.dragX = x
        }
    }
    // Holding something dragged over a button brings that window up, to drop it there.
    Timer {
        id: raise
        interval: 500
        onTriggered: if (bar.dragTarget?.launcher === false) bar.dragTarget.activate()
    }
    Timer {
        interval: bar.wanted ? 120 : bar.introduced ? 450 : 4000
        running: bar.wanted !== bar.revealed
        onTriggered: {
            bar.revealed = bar.wanted
            bar.introductionDone()
        }
    }

    readonly property rect inputArea: revealed ? Qt.rect(body.x, 0, body.width, height) : Qt.rect(strip.x, height - stripHeight, strip.width, stripHeight)
    onInputAreaChanged: Shell.setInputArea(bar, inputArea)

    Item {
        anchors.fill: parent
        HoverHandler { id: hover }

        // What is left when the bar is hidden. White with a dark rim, so it shows up on any window.
        Rectangle {
            id: strip
            anchors { bottom: parent.bottom; bottomMargin: -1; horizontalCenter: parent.horizontalCenter }
            width: Math.min(body.width, Math.max(120, Math.min(body.width * 0.7, 480))) // never wider than the bar, or its ends would hide the bar again
            height: bar.stripHeight + 1
            topLeftRadius: 3
            topRightRadius: 3
            color: bar.tasks.anyTaskDemandsAttention ? Kirigami.Theme.focusColor : "#f2f2f2" // highlightColor is too dim for this on dark themes
            border.color: "#80000000"
            opacity: bar.revealed ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.longDuration } }
        }

        Rectangle {
            id: body
            readonly property color back: Kirigami.Theme.backgroundColor
            readonly property bool dark: back.hslLightness < 0.5
            anchors.horizontalCenter: parent.horizontalCenter
            y: bar.revealed ? 0 : height
            width: row.width + 2 * bar.edge
            height: bar.barHeight + 1 // the bottom border stays off screen
            topLeftRadius: 12
            topRightRadius: 12
            border.color: dark ? Qt.lighter(back, 2.6) : Qt.darker(back, 1.5)
            gradient: Gradient {
                GradientStop { position: 0; color: body.dark ? Qt.darker(body.back, 1.2) : Qt.lighter(body.back, 1.05) }
                GradientStop { position: 1; color: body.dark ? Qt.darker(body.back, 2.2) : Qt.darker(body.back, 1.12) }
            }
            Behavior on y { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic } }

            Row {
                id: row
                x: bar.edge
                y: 1
                Repeater {
                    model: bar.tasks
                    TaskButton { panel: bar }
                }
                Item {
                    id: listButton
                    width: bar.listWidth
                    height: bar.barHeight
                    Face {
                        anchors.fill: parent
                        hovered: listMouse.containsMouse
                    }
                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        opacity: 0.6
                        Repeater {
                            model: 3
                            Rectangle { width: 22; height: 3; color: Kirigami.Theme.textColor }
                        }
                    }
                    MouseArea {
                        id: listMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: bar.showList()
                        Accessible.role: Accessible.Button
                        Accessible.name: qsTr("Window list and options")
                    }
                }
            }
        }
    }
}
