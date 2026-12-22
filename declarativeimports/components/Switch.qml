/*
    SPDX-FileCopyrightText: 2019 Michail Vourlakos <mvourlakos@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Templates as T

T.Switch {
    id: control
    implicitWidth: indicator.implicitWidth
    implicitHeight: indicator.implicitHeight
    hoverEnabled: true
    opacity: enabled ? 1 : 0.4

    indicator: Rectangle {
        implicitWidth: 38
        implicitHeight: 22
        radius: height / 2
        color: control.checked ? Look.accent : Look.buttonHover
        border.width: control.visualFocus ? 2 : 0
        border.color: Look.text

        Behavior on color { ColorAnimation { duration: Look.duration } }

        Rectangle {
            x: 2 + control.visualPosition * (parent.width - width - 4)
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            radius: 9
            color: Look.text

            Behavior on x {
                enabled: !control.down
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
        }
    }
}
