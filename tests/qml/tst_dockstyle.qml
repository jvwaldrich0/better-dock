/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

// Changing the background style, and coming back to the Plasma theme with the options it had.

import QtQuick
import QtTest
import "../../shell/package/contents/controls/code/DockStyle.js" as DockStyle

TestCase {
    name: "DockStyle"

    QtObject {
        id: configuration
        property int backgroundStyle
        property bool useThemePanel
        property int panelSize
        property int backgroundRadius
        property int screenEdgeMargin
        property string themeBackgroundOptions
    }

    function init() {
        configuration.backgroundStyle = DockStyle.THEME;
        configuration.useThemePanel = false;
        configuration.panelSize = 40;
        configuration.backgroundRadius = 12;
        configuration.screenEdgeMargin = 5;
        configuration.themeBackgroundOptions = "";
    }

    function test_notchTouchesTheEdge() {
        DockStyle.apply(configuration, DockStyle.NOTCH);
        compare(configuration.backgroundStyle, DockStyle.NOTCH);
        compare(configuration.screenEdgeMargin, -1);
        compare(configuration.panelSize, 100);
        compare(configuration.backgroundRadius, -1);
        compare(configuration.useThemePanel, true);
    }

    function test_islandFloats() {
        DockStyle.apply(configuration, DockStyle.ISLAND);
        compare(configuration.screenEdgeMargin, 8);
    }

    function test_islandKeepsABiggerGap() {
        configuration.screenEdgeMargin = 20;
        DockStyle.apply(configuration, DockStyle.ISLAND);
        compare(configuration.screenEdgeMargin, 20);
    }

    // What was changed while a style was on doesn't replace what the theme had.
    function test_themeOptionsComeBack() {
        DockStyle.apply(configuration, DockStyle.NOTCH);
        DockStyle.apply(configuration, DockStyle.ISLAND);
        configuration.panelSize = 80;
        configuration.backgroundRadius = 30;
        DockStyle.apply(configuration, DockStyle.THEME);
        compare(configuration.backgroundStyle, DockStyle.THEME);
        compare(configuration.panelSize, 40);
        compare(configuration.backgroundRadius, 12);
        compare(configuration.screenEdgeMargin, 5);
    }

    // Notch to Island keeps the thickness and the corners chosen for them.
    function test_betweenStylesKeepsTheOptions() {
        DockStyle.apply(configuration, DockStyle.NOTCH);
        configuration.panelSize = 80;
        configuration.backgroundRadius = 30;
        DockStyle.apply(configuration, DockStyle.ISLAND);
        compare(configuration.panelSize, 80);
        compare(configuration.backgroundRadius, 30);
    }

    function test_sameStyleChangesNothing() {
        DockStyle.apply(configuration, DockStyle.THEME);
        compare(configuration.panelSize, 40);
        compare(configuration.useThemePanel, false);
    }

    function test_nothingSaved() {
        configuration.backgroundStyle = DockStyle.ISLAND;
        configuration.themeBackgroundOptions = "broken";
        DockStyle.apply(configuration, DockStyle.THEME);
        compare(configuration.backgroundStyle, DockStyle.THEME);
        compare(configuration.panelSize, 40);
    }
}
