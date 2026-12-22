/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

// The spring behind the zoom. The steps are given by hand, so the results don't depend on the
// frame rate of the machine that runs the test.

import QtQuick
import QtTest
import "../../declarativeimports/components" as Components

TestCase {
    id: testCase
    name: "SmoothFollower"

    readonly property real frame: 1 / 60

    Item { id: first; property real zoom: 1 }
    Item { id: second; property real zoom: 1 }

    Components.SmoothFollower { id: follower; target: first; property: "zoom" }
    Components.SmoothFollower { id: neighbour; target: second; property: "zoom" }

    function init() {
        follower.stop();
        neighbour.stop();
        follower.rate = 26;
        neighbour.rate = 26;
        first.zoom = 1;
        second.zoom = 1;
    }

    // Rises on every frame, never passes the target, and lands exactly on it.
    function test_risesWithoutJumpsAndLands() {
        follower.follow(1.6);
        compare(first.zoom, 1, "the first change must wait for a frame");

        let last = 1;
        let biggest = 0;
        let frames = 0;
        while (follower.running && frames < 200) {
            follower.advance(frame);
            verify(first.zoom >= last, "went back at frame " + frames);
            verify(first.zoom <= 1.6, "overshot at frame " + frames);
            biggest = Math.max(biggest, first.zoom - last);
            last = first.zoom;
            frames++;
        }
        compare(first.zoom, 1.6);
        verify(frames > 12, "it took only " + frames + " frames");
        verify(biggest < 0.6 * 0.2, "a single frame moved " + biggest);
    }

    // The motion is the same at 60 and at 240 Hz.
    function test_sameMotionAtAnyRefreshRate() {
        follower.follow(1.6);
        neighbour.follow(1.6);
        for (let i = 0; i < 6; ++i) {
            follower.advance(frame);
            for (let j = 0; j < 4; ++j) {
                neighbour.advance(frame / 4);
            }
            fuzzyCompare(first.zoom, second.zoom, 1e-9);
        }
        verify(first.zoom > 1.1);
    }

    // Two items that trade their zoom keep the same total length on every frame.
    function test_totalStaysConstant() {
        first.zoom = 1.6;
        follower.follow(1);
        neighbour.follow(1.6);
        for (let i = 0; i < 20; ++i) {
            follower.advance(frame);
            neighbour.advance(frame);
            fuzzyCompare(first.zoom + second.zoom, 2.6, 0.002);
        }
    }

    // A new target halfway keeps the speed instead of starting over.
    function test_newTargetKeepsTheSpeed() {
        follower.follow(1.6);
        for (let i = 0; i < 4; ++i) {
            follower.advance(frame);
        }
        const speed = follower.velocity;
        verify(speed > 0);
        follower.follow(1.8);
        compare(follower.velocity, speed);
    }

    function test_rateZeroIsInstant() {
        follower.rate = 0;
        follower.follow(1.6);
        compare(first.zoom, 1.6);
        compare(follower.running, false);
    }

    // The launcher animation writes the same property; the follower gives way to it.
    function test_givesWayToAnotherAnimation() {
        follower.follow(1.6);
        follower.advance(frame);
        first.zoom = 1.05;
        follower.advance(frame);
        compare(first.zoom, 1.05);
        compare(follower.running, false);
    }
}
