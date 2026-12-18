// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.kirigami as Kirigami

// The raised glass look of the active window's button.
Rectangle {
    property bool raised: false
    property bool hovered: false
    readonly property color ink: Kirigami.Theme.textColor

    function tint(amount) { return Qt.rgba(ink.r, ink.g, ink.b, amount) }

    gradient: Gradient {
        GradientStop { position: 0; color: tint(raised ? 0.42 : hovered ? 0.2 : 0) }
        GradientStop { position: 1; color: tint(raised ? 0.16 : hovered ? 0.06 : 0) }
    }
    Rectangle {
        width: parent.width
        height: 1
        color: tint(raised ? 0.6 : 0)
    }
}
