/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Templates as T

T.TabButton {
    id: control
    implicitWidth: contentItem.implicitWidth + 20
    implicitHeight: 30
    hoverEnabled: true
    opacity: enabled ? 1 : 0.4

    contentItem: Text {
        text: control.text
        font: control.font
        elide: Text.ElideRight
        color: control.checked ? Look.accentText : Look.text
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: Look.buttonRadius
        color: control.checked ? Look.accent : (control.hovered ? Look.buttonHover : "transparent")
        border.width: control.visualFocus ? 2 : 0
        border.color: Look.text

        Behavior on color { ColorAnimation { duration: Look.duration } }
    }
}
