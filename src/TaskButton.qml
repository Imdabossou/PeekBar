// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

Item {
    id: button

    required property int index
    required property var model
    required property Bar panel
    readonly property var tasks: panel.tasks
    readonly property bool launcher: model.IsLauncher === true
    readonly property bool attention: model.IsDemandingAttention === true

    width: launcher ? panel.launcherWidth : panel.taskWidth
    height: panel.barHeight

    // Tells KWin where the button is, so windows minimise into it.
    function publish() {
        if (!launcher)
            tasks.requestPublishDelegateGeometry(tasks.makeModelIndex(index), Qt.rect(mapToItem(null, 0, 0).x, 0, width, height), button)
    }
    onXChanged: Qt.callLater(publish)
    onWidthChanged: Qt.callLater(publish)
    Component.onCompleted: Qt.callLater(publish)
    Connections {
        target: button.panel
        function onBarXChanged() { Qt.callLater(button.publish) }
    }

    function activate() {
        tasks.requestActivate(tasks.makeModelIndex(index))
    }
    function showMenu() {
        // The row can move while the menu is open, so keep hold of the window itself.
        const task = tasks.makePersistentModelIndex(index)
        const url = model.LauncherUrlWithoutIcon
        const pinned = tasks.launcherPosition(url) !== -1
        const entries = []
        if (launcher || model.CanLaunchNewInstance)
            entries.push({ text: launcher ? qsTr("Open") : qsTr("New Window"), icon: "window-new", run: () => tasks.requestNewInstance(task) })
        if (pinned)
            entries.push({ text: qsTr("Unpin"), icon: "window-unpin", run: () => tasks.requestRemoveLauncher(url) })
        else if (url && url.toString() !== "")
            entries.push({ text: qsTr("Pin to PeekBar"), icon: "window-pin", run: () => tasks.requestAddLauncher(url) })
        if (model.IsWindow) {
            if (entries.length)
                entries.push({})
            entries.push({ text: qsTr("Minimise"), icon: "window-minimize", checked: model.IsMinimized === true, enabled: model.IsMinimizable === true, run: () => tasks.requestToggleMinimized(task) })
            entries.push({ text: qsTr("Maximise"), icon: "window-maximize", checked: model.IsMaximized === true, enabled: model.IsMaximizable === true, run: () => tasks.requestToggleMaximized(task) })
            entries.push({ text: qsTr("Close"), icon: "window-close", enabled: model.IsClosable === true, run: () => tasks.requestClose(task) })
        }
        panel.popup(button, entries)
    }

    Face {
        anchors.fill: parent
        raised: !button.launcher && button.model.IsActive === true
        hovered: mouse.containsMouse
    }
    Rectangle {
        visible: button.attention
        width: parent.width
        height: 3
        color: Kirigami.Theme.highlightColor
    }
    Kirigami.Icon {
        id: icon
        x: button.launcher || button.width < 80 ? (button.width - width) / 2 : 10
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(32, button.width - 4) // shrinks when there are very many windows
        height: width
        source: button.model.decoration
        opacity: button.model.IsMinimized === true || button.model.IsStartup === true ? 0.55 : 1
    }
    Text {
        visible: !button.launcher && button.width >= 80
        anchors { left: icon.right; right: parent.right; leftMargin: 9; rightMargin: 9; verticalCenter: parent.verticalCenter }
        text: button.model.display ?? ""
        textFormat: Text.PlainText
        maximumLineCount: 1
        elide: Text.ElideRight
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.1
        color: Kirigami.Theme.textColor
        opacity: button.model.IsMinimized === true ? 0.6 : 1
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: event => {
            const task = button.tasks.makeModelIndex(button.index)
            if (event.button === Qt.RightButton)
                button.showMenu()
            else if (button.launcher || event.button === Qt.MiddleButton)
                button.tasks.requestNewInstance(task)
            else if (button.model.IsActive)
                button.tasks.requestToggleMinimized(task)
            else
                button.tasks.requestActivate(task)
        }
        Accessible.role: Accessible.Button
        Accessible.name: button.model.display ?? ""
    }
}
