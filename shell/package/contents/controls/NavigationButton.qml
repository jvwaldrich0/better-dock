/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

import org.kde.kirigami as Kirigami

import lu.waldrich.betterdock.components 1.0 as LatteComponents

//! A page in the side bar of the Edit Dock window
T.AbstractButton {
    id: button

    property string iconName: ""
    property bool shown: true
    //! its place in the side bar, which is its parent
    property int tabIndex: 0

    checked: parent !== null && parent.currentIndex === tabIndex
    onClicked: parent.currentIndex = tabIndex

    Accessible.role: Accessible.PageTab
    Accessible.name: text

    width: parent ? parent.width : implicitWidth
    height: 38
    visible: shown
    implicitWidth: 150
    hoverEnabled: true

    contentItem: RowLayout {
        spacing: 10

        Kirigami.Icon {
            Layout.leftMargin: 10
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            source: button.iconName
        }

        Text {
            Layout.fillWidth: true
            Layout.rightMargin: 6
            text: button.text
            font: button.font
            elide: Text.ElideRight
            color: button.checked ? LatteComponents.Look.accentText : LatteComponents.Look.text
        }
    }

    background: Rectangle {
        y: 1
        width: parent.width
        height: Math.max(0, parent.height - 2)
        radius: LatteComponents.Look.buttonRadius + 1
        color: button.checked ? LatteComponents.Look.accent : (button.hovered ? LatteComponents.Look.button : "transparent")
        border.width: button.visualFocus ? 2 : 0
        border.color: LatteComponents.Look.text

        Behavior on color { ColorAnimation { duration: LatteComponents.Look.duration } }
    }
}
