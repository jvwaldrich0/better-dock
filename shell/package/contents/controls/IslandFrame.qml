/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

import org.kde.kirigami as Kirigami

import lu.waldrich.betterdock.core 0.2 as LatteCore
import lu.waldrich.betterdock.components 1.0 as LatteComponents

//! The window's own background: a black rounded panel that floats inside of a transparent window,
//! which leaves room for its shadow. Without compositing there is no transparency, so it fills it.
Item {
    id: frame

    readonly property int gap: LatteCore.WindowSystem.compositingActive ? 14 : 0
    default property alias content: panel.data

    Kirigami.ShadowedRectangle {
        id: panel
        anchors.fill: parent
        anchors.margins: frame.gap
        radius: frame.gap > 0 ? LatteComponents.Look.windowRadius : 0
        color: LatteComponents.Look.window
        border.width: 1
        border.color: "#303033"
        shadow.size: frame.gap
        shadow.yOffset: 2
        shadow.color: Qt.rgba(0, 0, 0, 0.55)
    }
}
