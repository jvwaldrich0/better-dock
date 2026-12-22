/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

.pragma library

//! The outline of a background that swells around the items that are zoomed.
//!
//! bumps: [{center, extent, height}], what each item takes along the length and how much it grew.

//! The points the swelling passes through: each item at its own height, and flat one item further
//! than the last ones. It never starts before the background does.
function knots(bumps, length) {
    var sorted = bumps.filter(function (b) { return b.height > 0 && b.extent > 0; })
                      .sort(function (a, b) { return a.center - b.center; });

    if (sorted.length === 0) {
        return [];
    }

    var first = sorted[0];
    var last = sorted[sorted.length - 1];
    var points = [{x: Math.max(Math.min(0, first.center - 1), first.center - 1.5 * first.extent), y: 0}];

    for (var i = 0; i < sorted.length; ++i) {
        var item = sorted[i];
        var before = points[points.length - 1];

        if (item.center - before.x < 0.5) {
            before.y = Math.max(before.y, item.height);
            continue;
        }

        points.push({x: item.center, y: item.height});
    }

    points.push({x: Math.min(Math.max(length, last.center + 1), last.center + 1.5 * last.extent), y: 0});
    return points;
}

//! Slopes of a monotone cubic (Fritsch-Carlson, harmonic mean): the curve has no waves of its own,
//! its crests are exactly at the items.
function slopes(points) {
    var result = [0];

    for (var i = 1; i < points.length - 1; ++i) {
        var h0 = points[i].x - points[i-1].x;
        var h1 = points[i+1].x - points[i].x;
        var d0 = (points[i].y - points[i-1].y) / h0;
        var d1 = (points[i+1].y - points[i].y) / h1;

        if (d0 * d1 <= 0) {
            result.push(0);
        } else {
            var w0 = 2*h1 + h0;
            var w1 = h1 + 2*h0;
            result.push((w0 + w1) / (w0/d0 + w1/d1));
        }
    }

    result.push(0);
    return result;
}

//! How far the curve is smoothed, in items, and how much higher than them it gets
var SOFTNESS = 0.7;
var HEADROOM = 1.05;
var WEIGHTS = [0.06, 0.12, 0.2, 0.24, 0.2, 0.12, 0.06];

function smoothstep(t) {
    var c = Math.max(0, Math.min(1, t));
    return c * c * (3 - 2*c);
}

//! A function that gives the height of the swelling at any place of the length: a soft hill, with
//! nothing at the two ends.
function swelling(bumps, length) {
    var points = knots(bumps, length);
    var reach = reachOf(bumps);
    var hill = softened(points, reach, length);

    //! smoothing takes the most from a lonely crest; give it back, so it still clears its item
    for (var round = 0; round < 2; ++round) {
        var raised = points.map(function (p, i) {
            var wanted = i > 0 && i < points.length - 1 ? heightAt(bumps, p.x) * HEADROOM : 0;
            return {x: p.x, y: p.y + Math.max(0, Math.min(wanted / 2, wanted - hill(p.x)))};
        });
        points = raised;
        hill = softened(points, reach, length);
    }

    return hill;
}

function reachOf(bumps) {
    return SOFTNESS * bumps.reduce(function (extent, b) { return Math.max(extent, b.extent); }, 1);
}

function heightAt(bumps, center) {
    return bumps.reduce(function (height, b) {
        return Math.abs(b.center - center) < 0.5 ? Math.max(height, b.height) : height;
    }, 0);
}

function softened(points, reach, length) {
    if (points.length < 3) {
        return function () { return 0; };
    }

    var curve = interpolation(points);
    var from = points[0].x - reach;
    var to = points[points.length - 1].x + reach;

    return function (x) {
        if (x <= from || x >= to) {
            return 0;
        }

        var sum = 0;

        for (var i = 0; i < WEIGHTS.length; ++i) {
            sum += WEIGHTS[i] * curve(x + reach * (i - 3) / 3);
        }

        return sum * smoothstep(x / reach) * smoothstep((length - x) / reach);
    };
}

function interpolation(points) {

    if (points.length < 3) {
        return function () { return 0; };
    }

    var m = slopes(points);

    return function (x) {
        if (x <= points[0].x || x >= points[points.length - 1].x) {
            return 0;
        }

        var i = 0;
        while (x > points[i+1].x) {
            ++i;
        }

        var h = points[i+1].x - points[i].x;
        var t = (x - points[i].x) / h;
        var t2 = t * t;
        var t3 = t2 * t;

        return points[i].y * (2*t3 - 3*t2 + 1) + m[i]*h * (t3 - 2*t2 + t)
                + points[i+1].y * (3*t2 - 2*t3) + m[i+1]*h * (t3 - t2);
    };
}

//! The free side of the background from its end to its start, with its two round corners, as
//! [{x, y}]; y grows away from the screen edge.
function outline(length, thickness, startRadius, endRadius, bumps) {
    var swell = swelling(bumps, length);
    var ends = knots(bumps, length);
    var points = [];
    var add = function (x, y) { points.push({x: x, y: y + swell(x)}); };
    var arcSteps = function (radius) { return Math.max(6, Math.ceil(radius / 1.5)); };

    var steps = endRadius > 0 ? arcSteps(endRadius) : 0;
    for (var i = 0; i <= steps; ++i) {
        var a = steps > 0 ? (i / steps) * Math.PI / 2 : Math.PI / 2;
        add(length - endRadius * (1 - Math.cos(a)), thickness - endRadius * (1 - Math.sin(a)));
    }

    if (ends.length > 0) {
        //! only where it is not flat, this runs on every frame
        var margin = reachOf(bumps);
        var from = Math.min(length - endRadius, ends[ends.length - 1].x + margin);
        var to = Math.max(startRadius, ends[0].x - margin);
        var count = Math.max(1, Math.ceil((from - to) / 3));
        for (var j = 0; j <= count; ++j) {
            add(from - (from - to) * j / count, thickness);
        }
    }

    steps = startRadius > 0 ? arcSteps(startRadius) : 0;
    for (var k = 0; k <= steps; ++k) {
        var b = steps > 0 ? (k / steps) * Math.PI / 2 : 0;
        add(startRadius * (1 - Math.sin(b)), thickness - startRadius * (1 - Math.cos(b)));
    }

    return points;
}

//! Where the outline is in every stripe of the length that the swelling reaches, 0 for the others.
//! It is what the compositor needs to blur behind it.
function stripes(length, thickness, startRadius, endRadius, bumps, width) {
    if (knots(bumps, length).length === 0) {
        return [];
    }

    var swell = swelling(bumps, length);
    var result = [];

    for (var x = 0; x < length; x += width) {
        var middle = Math.min(length, x + width / 2);
        var extra = swell(middle);
        var base = thickness;

        if (middle < startRadius) {
            base -= startRadius - Math.sqrt(startRadius*startRadius - Math.pow(startRadius - middle, 2));
        } else if (middle > length - endRadius) {
            base -= endRadius - Math.sqrt(endRadius*endRadius - Math.pow(middle - length + endRadius, 2));
        }

        result.push(extra >= 0.5 ? Math.floor(base + extra) : 0);
    }

    return result;
}
