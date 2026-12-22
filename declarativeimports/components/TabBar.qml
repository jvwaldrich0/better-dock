/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Templates as T

//! A row of choices in one piece, with the current one filled with the accent color
T.TabBar {
    id: control
    implicitWidth: contentItem.contentWidth
    implicitHeight: 30

    contentItem: ListView {
        model: control.contentModel
        currentIndex: control.currentIndex
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        spacing: control.spacing
    }

    background: Rectangle {
        radius: Look.buttonRadius
        color: Look.button
    }
}
