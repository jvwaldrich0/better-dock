/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma Singleton

import QtQuick

//! The colors and measures of the Edit Dock window, the same ones Dynamic Island uses
QtObject {
    readonly property color window: "#000000"
    readonly property color surface: "#161618"
    readonly property color button: "#2a2a2d"
    readonly property color buttonHover: "#3a3a3d"
    readonly property color line: "#1fffffff"
    readonly property color text: "#ffffff"
    readonly property color subtleText: "#9aa3ad"
    readonly property color accent: "#0a84ff"
    readonly property color accentText: "#ffffff"

    readonly property int windowRadius: 22
    readonly property int cardRadius: 14
    readonly property int buttonRadius: 9
    readonly property int duration: 140

    //! The backgrounds Dynamic Island offers
    readonly property var backgrounds: ["#000000", "#1c1c1e", "#0b1f33", "#1e1033", "#0f2a1d", "#2a1512", "#f2f2f7", "#fff4dc"]
}
