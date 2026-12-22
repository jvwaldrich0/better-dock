/*
    SPDX-FileCopyrightText: 2019 Michail Vourlakos <mvourlakos@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick 2.7
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.1

import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami 2.20 as Kirigami

import lu.waldrich.betterdock.components 1.0 as LatteComponents

Item{
    id: button
    width: visibleButton.width
    height: visibleButton.height

    signal pressedChanged(bool pressed);

    property bool checked: false

    property bool iconPositionReversed: false
    property string text: "Default Text"
    property string tooltip: ""

    readonly property bool containsMouse: tooltipBtn.hovered
    implicitHeight: visibleButton.height

    readonly property color appliedTextColor: checked ? checkedTextColor : textColor
    readonly property color appliedBackgroundColor: checked ? checkedBackgroundColor : backgroundColor
    readonly property color appliedBorderColor: checked ? checkedBorderColor : borderColor

    readonly property color textColor: LatteComponents.Look.text
    readonly property color backgroundColor: containsMouse ? LatteComponents.Look.buttonHover : LatteComponents.Look.window
    readonly property color borderColor: LatteComponents.Look.line

    readonly property color checkedTextColor: LatteComponents.Look.accentText
    readonly property color checkedBackgroundColor: LatteComponents.Look.accent
    readonly property color checkedBorderColor: checkedBackgroundColor

    property Component icon

    Item{
        id: visibleButtonRoot
        width: visibleButton.width
        height: visibleButton.height

        Rectangle {
            id: visibleButton
            width: buttonRow.width + 6 * margin
            height: buttonRow.height + 2 * margin
            radius: height / 2
            color: appliedBackgroundColor
            border.width: 1
            border.color: appliedBorderColor

            Behavior on color { ColorAnimation { duration: LatteComponents.Look.duration } }

            readonly property int margin: Kirigami.Units.smallSpacing

            RowLayout{
                id: buttonRow
                anchors.centerIn: parent
                spacing: Kirigami.Units.smallSpacing
                layoutDirection: iconPositionReversed ? Qt.RightToLeft : Qt.LeftToRight

                Loader {
                    width: height
                    height: textLbl.implicitHeight
                    active: button.icon
                    sourceComponent: button.icon
                    visible: active

                    readonly property color iconColor: button.appliedTextColor
                }

                PlasmaComponents.Label{
                    id: textLbl
                    text: button.text
                    color: button.appliedTextColor
                }
            }
        }
    }

    PlasmaComponents.Button {
        id: tooltipBtn
        anchors.fill: visibleButtonRoot
        opacity: 0

        QQC2.ToolTip.text: button.tooltip
        QQC2.ToolTip.visible: hovered && button.tooltip.length > 0

        onPressedChanged: button.pressedChanged(pressed)
    }
}
