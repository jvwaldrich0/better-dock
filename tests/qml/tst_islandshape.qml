/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

// The outline of Notch and Island, checked on the pixels it draws.

import QtQuick
import QtTest
import org.kde.plasma.core as PlasmaCore
import "../../declarativeimports/components" as Components

TestCase {
    id: testCase
    name: "IslandShape"
    when: windowShown
    visible: true
    width: 200
    height: 200

    Rectangle {
        id: canvas
        anchors.fill: parent
        color: "white"

        Components.IslandShape {
            id: island
            x: isHorizontal ? 50 : 100
            y: isHorizontal ? 100 : 50
            width: isHorizontal ? 100 : 40
            height: isHorizontal ? 40 : 100
            radius: 16
            earSize: 12
            fillColor: "black"
        }
    }

    function init() {
        island.pill = 0;
        island.startIsFree = true;
        island.endIsFree = true;
        island.radius = 16;
        island.earSize = 12;
        island.bumps = [];
        island.location = PlasmaCore.Types.TopEdge;
    }

    function isDrawn(image, x, y) {
        return image.red(x, y) < 128;
    }

    // Just past both ends, next to the edge: where the ears are.
    function earPoints(location) {
        switch (location) {
        case PlasmaCore.Types.BottomEdge: return [[47, 138], [152, 138]];
        case PlasmaCore.Types.LeftEdge: return [[101, 47], [101, 152]];
        case PlasmaCore.Types.RightEdge: return [[138, 47], [138, 152]];
        default: return [[47, 101], [152, 101]];
        }
    }

    function test_earsJoinTheEdge_data() {
        return [
            {tag: "top", location: PlasmaCore.Types.TopEdge, inner: [51, 138]},
            {tag: "bottom", location: PlasmaCore.Types.BottomEdge, inner: [51, 101]},
            {tag: "left", location: PlasmaCore.Types.LeftEdge, inner: [138, 51]},
            {tag: "right", location: PlasmaCore.Types.RightEdge, inner: [101, 51]}
        ];
    }

    function test_earsJoinTheEdge(data) {
        island.location = data.location;
        const ears = earPoints(data.location);

        let image = grabImage(canvas);
        verify(isDrawn(image, 120, 120), "the body is not drawn");
        verify(isDrawn(image, ears[0][0], ears[0][1]), "no ear at the start");
        verify(isDrawn(image, ears[1][0], ears[1][1]), "no ear at the end");
        verify(!isDrawn(image, data.inner[0], data.inner[1]), "the corner away from the edge is not round");

        island.pill = 1;
        image = grabImage(canvas);
        verify(isDrawn(image, 120, 120), "the body is not drawn");
        verify(!isDrawn(image, ears[0][0], ears[0][1]), "an island has no ears");
        verify(!isDrawn(image, ears[1][0], ears[1][1]), "an island has no ears");
    }

    // Against the side of the screen there is no room for an ear, whatever way the shape was turned.
    function test_blockedEndHasNoEar_data() {
        return earPointsRows();
    }

    function earPointsRows() {
        return [
            {tag: "top", location: PlasmaCore.Types.TopEdge},
            {tag: "bottom", location: PlasmaCore.Types.BottomEdge},
            {tag: "left", location: PlasmaCore.Types.LeftEdge},
            {tag: "right", location: PlasmaCore.Types.RightEdge}
        ];
    }

    function test_blockedEndHasNoEar(data) {
        island.location = data.location;
        island.startIsFree = false;
        const ears = earPoints(data.location);
        const image = grabImage(canvas);
        verify(!isDrawn(image, ears[0][0], ears[0][1]), "an ear past the side of the screen");
        verify(isDrawn(image, ears[1][0], ears[1][1]), "the other ear is gone");
    }

    function test_sizesStayInside() {
        island.radius = 500;
        compare(island.cornerRadius, 20);
        island.earSize = 500;
        compare(island.ear, 20);
        island.pill = 0.5;
        compare(island.ear, 0);
        compare(island.edgeRadius, 0);
        island.pill = 1;
        compare(island.edgeRadius, 20);
    }

    // The item is near the start of the length: it must swell there, on the free side.
    function test_swells_around_a_zoomed_item_data() {
        return [
            {tag: "top", location: PlasmaCore.Types.TopEdge, inside: [80, 146], flat: [135, 146], edge: [80, 96]},
            {tag: "bottom", location: PlasmaCore.Types.BottomEdge, inside: [80, 94], flat: [135, 94], edge: [80, 144]},
            {tag: "left", location: PlasmaCore.Types.LeftEdge, inside: [146, 80], flat: [146, 135], edge: [96, 80]},
            {tag: "right", location: PlasmaCore.Types.RightEdge, inside: [94, 80], flat: [94, 135], edge: [144, 80]}
        ];
    }

    function test_swells_around_a_zoomed_item(data) {
        island.location = data.location;
        island.pill = 1;
        island.bumps = [{center: 30, extent: 30, height: 14}];
        waitForRendering(canvas);
        var image = grabImage(canvas);
        verify(isDrawn(image, data.inside[0], data.inside[1]), "swells around the item");
        verify(!isDrawn(image, data.flat[0], data.flat[1]), "flat away from it");
        verify(!isDrawn(image, data.edge[0], data.edge[1]), "flat at the screen edge");

        island.bumps = [];
        waitForRendering(canvas);
        image = grabImage(canvas);
        verify(!isDrawn(image, data.inside[0], data.inside[1]), "flat again");
    }
}
