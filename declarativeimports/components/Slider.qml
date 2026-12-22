/*
    SPDX-FileCopyrightText: 2019 Michail Vourlakos <mvourlakos@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick 2.7
import QtQuick.Templates 2.0 as T
import org.kde.kirigami 2.20 as Kirigami

T.Slider {
    id: control

    implicitWidth: Math.max(background ? background.implicitWidth : 0,
        Math.max(handle ? handle.implicitWidth : 0,
                 handle ? handle.implicitWidth : 0) + leftPadding + rightPadding)
    implicitHeight: Math.max(background ? background.implicitHeight : 0,
        Math.max(handle ? handle.implicitHeight : 0,
                 handle ? handle.implicitHeight : 0) + topPadding + bottomPadding)

    //padding: 3*Kirigami.Units.smallSpacing //5//Kirigami.Units.gridUnit
    topPadding: 3*Kirigami.Units.smallSpacing
    bottomPadding: 3*Kirigami.Units.smallSpacing
    leftPadding: Kirigami.Units.smallSpacing
    rightPadding: Kirigami.Units.smallSpacing

    snapMode: T.Slider.SnapOnRelease

    readonly property bool minimumInternalValueIsSet: (minimumInternalValue!==from && minimumInternalValue !== -10000)
    property int minimumInternalValue: -10000

    readonly property bool isUnderMinimum: minimumInternalValueIsSet && value < minimumInternalValue

    hoverEnabled: true
    opacity: enabled ? 1 : 0.4

    handle: Rectangle {
        readonly property bool horizontal: control.orientation === Qt.Horizontal
        x: control.leftPadding + (horizontal ? control.visualPosition * (control.availableWidth - width) : (control.availableWidth - width) / 2)
        y: control.topPadding + (horizontal ? (control.availableHeight - height) / 2 : control.visualPosition * (control.availableHeight - height))
        implicitWidth: 16
        implicitHeight: 16
        radius: 8
        color: Look.text
        scale: control.pressed ? 1.2 : (control.hovered ? 1.1 : 1)
        border.width: control.visualFocus ? 2 : 0
        border.color: Look.accent

        Behavior on scale { NumberAnimation { duration: Look.duration; easing.type: Easing.OutCubic } }
    }

    background: Rectangle {
        readonly property bool horizontal: control.orientation === Qt.Horizontal
        x: control.leftPadding + (horizontal ? 0 : (control.availableWidth - width) / 2)
        y: control.topPadding + (horizontal ? (control.availableHeight - height) / 2 : 0)
        implicitWidth: horizontal ? Kirigami.Units.gridUnit * 8 : 4
        implicitHeight: horizontal ? 4 : Kirigami.Units.gridUnit * 8
        width: horizontal ? control.availableWidth : implicitWidth
        height: horizontal ? implicitHeight : control.availableHeight
        radius: 2
        color: Look.buttonHover

        Rectangle {
            x: parent.horizontal && control.mirrored ? parent.width - width : 0
            y: parent.horizontal ? 0 : parent.height - height
            width: parent.horizontal ? control.position * parent.width : parent.width
            height: parent.horizontal ? parent.height : control.position * parent.height
            radius: 2
            color: Look.accent
            opacity: control.isUnderMinimum ? 0.4 : 1
        }

        //! the smallest value that takes effect
        Rectangle {
            visible: control.minimumInternalValueIsSet
            x: (control.minimumInternalValue - control.from) / (control.to - control.from) * parent.width
            anchors.verticalCenter: parent.verticalCenter
            width: 2
            height: 12
            radius: 1
            color: Look.accent
        }
    }
}
