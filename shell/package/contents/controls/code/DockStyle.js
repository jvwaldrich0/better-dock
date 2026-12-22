/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

.pragma library

var THEME = 0;
var NOTCH = 1;
var ISLAND = 2;

//! The options a style has its own values for. What the user had for the Plasma theme comes back
//! when they return to it.
var OWN = ["panelSize", "backgroundRadius", "screenEdgeMargin"];

function apply(configuration, style) {
    var current = configuration.backgroundStyle;

    if (current === style) {
        return;
    }

    if (current === THEME) {
        var saved = {};
        OWN.forEach(function (key) { saved[key] = configuration[key]; });
        configuration.themeBackgroundOptions = JSON.stringify(saved);
    }

    configuration.useThemePanel = true;

    if (style === THEME) {
        var previous = {};
        try {
            previous = JSON.parse(configuration.themeBackgroundOptions);
        } catch (e) {
            //! nothing was saved, the options stay as they are
        }
        OWN.forEach(function (key) {
            if (typeof previous[key] === "number") {
                configuration[key] = previous[key];
            }
        });
    } else {
        if (current === THEME) {
            configuration.panelSize = 100;
            configuration.backgroundRadius = -1;
        }
        //! a notch is part of the screen edge, an island floats
        configuration.screenEdgeMargin = style === NOTCH ? -1 : Math.max(8, configuration.screenEdgeMargin);
    }

    configuration.backgroundStyle = style;
}
