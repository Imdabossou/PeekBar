// SPDX-License-Identifier: GPL-3.0-or-later
import QtCore
import QtQml
import QtQuick
import org.kde.taskmanager as TaskManager

QtObject {
    id: main

    property Settings settings: Settings {
        property bool autoHide: true
        property bool currentDesktopOnly: true
        property string pinned: '["preferred://filemanager"]'
    }
    property TaskManager.VirtualDesktopInfo desktops: TaskManager.VirtualDesktopInfo {}
    property TaskManager.ActivityInfo activities: TaskManager.ActivityInfo {}
    property TaskManager.TasksModel tasks: TaskManager.TasksModel {
        virtualDesktop: main.desktops.currentDesktop
        activity: main.activities.currentActivity
        filterByVirtualDesktop: main.settings.currentDesktopOnly
        filterByActivity: true
        groupMode: TaskManager.TasksModel.GroupDisabled
        sortMode: TaskManager.TasksModel.SortManual
        separateLaunchers: true
        hideActivatedLaunchers: false // pinned programs stay put while they run
        Component.onCompleted: {
            try {
                launcherList = JSON.parse(main.settings.pinned)
            } catch (e) {
                console.warn("Ignoring unreadable pinned programs:", e)
            }
            launcherListChanged.connect(() => main.settings.pinned = JSON.stringify(launcherList))
        }
    }
    property Instantiator bars: Instantiator {
        model: Shell.screens
        Bar {
            tasks: main.tasks
            settings: main.settings
        }
    }
}
