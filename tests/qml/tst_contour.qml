/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

// The outline of a background that swells around the zoomed items.

import QtQuick
import QtTest
import "../../declarativeimports/components/code/Contour.js" as Contour

TestCase {
    name: "Contour"

    readonly property var hill: [
        {center: 170, extent: 60, height: 20},
        {center: 240, extent: 80, height: 40},
        {center: 310, extent: 60, height: 20}
    ]

    function test_flat_without_bumps() {
        compare(Contour.swelling([], 500)(250), 0);
        compare(Contour.swelling([{center: 250, extent: 60, height: 0}], 500)(250), 0);
        compare(Contour.stripes(500, 60, 30, 30, [], 4).length, 0);
    }

    function test_clears_every_item_data() {
        return [
            {tag: "hill", bumps: hill},
            {tag: "alone", bumps: [{center: 240, extent: 80, height: 40}]},
            {tag: "first", bumps: [{center: 65, extent: 80, height: 40}, {center: 135, extent: 60, height: 6}]},
            {tag: "last", bumps: [{center: 435, extent: 80, height: 40}]}
        ];
    }

    function test_clears_every_item(data) {
        var swell = Contour.swelling(data.bumps, 500);
        data.bumps.forEach(function (b) {
            verify(swell(b.center) >= b.height - 0.5, b.center + ": " + swell(b.center));
        });
        for (var x = 0; x <= 500; ++x) {
            verify(swell(x) <= 40 * 1.2, "too high at " + x + ": " + swell(x));
        }
        compare(swell(0), 0);
        compare(swell(500), 0);
    }

    function test_is_smooth() {
        var swell = Contour.swelling(hill, 500);
        var before = swell(1) - swell(0);
        for (var x = 1; x < 500; ++x) {
            var step = swell(x + 1) - swell(x);
            verify(step > -1 && step < 1, "too steep at " + x);
            verify(Math.abs(step - before) < 0.06, "a corner at " + x + ": " + (step - before));
            before = step;
        }
    }

    // An item that starts to grow, or that is done, must not move the outline at once.
    function test_no_jump_when_an_item_joins() {
        var without = Contour.swelling(hill, 500);
        var joined = Contour.swelling(hill.concat([{center: 370, extent: 60, height: 0.05}]), 500);
        for (var x = 0; x <= 500; x += 5) {
            verify(Math.abs(without(x) - joined(x)) < 3, "jumps " + (joined(x) - without(x)) + " at " + x);
        }
    }

    function test_outline_is_the_rounded_rect_when_flat() {
        var points = Contour.outline(200, 60, 30, 20, []);
        compare(points[0].x, 200);
        compare(points[0].y, 40);
        fuzzyCompare(points[points.length - 1].x, 0, 0.001);
        fuzzyCompare(points[points.length - 1].y, 30, 0.001);
        points.forEach(function (p) { verify(p.y <= 60.001 && p.y >= 29.999 && p.x >= -0.001 && p.x <= 200.001); });
        // always toward the start, so the shape never crosses itself
        for (var i = 1; i < points.length; ++i) {
            verify(points[i].x <= points[i-1].x + 0.001);
        }
    }

    function test_outline_of_square_ends() {
        var points = Contour.outline(200, 60, 0, 0, []);
        compare(points[0].x, 200);
        compare(points[0].y, 60);
        compare(points[points.length - 1].x, 0);
        compare(points[points.length - 1].y, 60);
    }

    // The blur never gets out of what is drawn.
    function test_stripes_follow_the_swelling() {
        var stripes = Contour.stripes(500, 60, 30, 30, hill, 4);
        compare(stripes.length, 125);
        compare(stripes[0], 0);
        verify(stripes[60] >= 99 && stripes[60] <= 103, stripes[60]);
        var swell = Contour.swelling(hill, 500);
        stripes.forEach(function (reach, i) { verify(reach <= 60 + swell(i*4 + 2)); });
    }
}
