/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Templates as T

import lu.waldrich.betterdock.components 1.0 as LatteComponents

T.AbstractButton {
    id: swatch
    property color color: "black"
    property bool isCurrent: false

    implicitWidth: 26
    implicitHeight: 26
    hoverEnabled: true

    background: Rectangle {
        radius: width / 2
        color: "transparent"
        border.width: swatch.isCurrent ? 2 : 0
        border.color: LatteComponents.Look.accent

        Rectangle {
            anchors.fill: parent
            anchors.margins: swatch.isCurrent ? 4 : (swatch.hovered || swatch.visualFocus ? 1 : 2)
            radius: width / 2
            color: swatch.color
            border.width: 1
            border.color: "#50ffffff"
        }
    }

    contentItem: Text {
        text: swatch.text
        color: LatteComponents.Look.text
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
