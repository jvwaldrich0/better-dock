/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick

//! The card behind the options of a section. It lives inside of the header, the first item of the
//! section, because everything placed straight in a layout takes room in it.
Rectangle {
    required property Item header
    readonly property Item section: header.parent
    readonly property int gap: 6

    z: -1
    x: -header.x
    y: header.height + gap
    width: section && section.parent ? section.parent.width : 0
    height: section ? Math.max(0, section.height - header.y - y + 12) : 0
    radius: Look.cardRadius
    color: Look.surface
    border.width: 1
    border.color: Look.line
}
