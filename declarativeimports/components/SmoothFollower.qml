/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick

//! Moves a property toward a value as a critically damped spring: it starts softly, never overshoots
//! and keeps its speed when the value changes halfway, so there is never a jump.
//!
//! Each frame uses the exact solution for the time that passed, so the motion is the same at any
//! refresh rate. The spring is linear: when several followers with the same rate move together and
//! their values add up to a constant, what they draw adds up to a constant too. That is what keeps
//! the dock's length steady while the pointer slides along it.
FrameAnimation {
    id: follower

    property Item target: null
    property string property: ""
    property real to: 0
    //! How fast it follows, in 1/s; it gets 99% of the way in about 6.6/rate seconds. 0 is instant.
    property real rate: 26
    //! Distance at which it lands on the exact value and stops
    property real epsilon: 0.001

    property real velocity: 0
    property real _last: 0

    function follow(value) {
        to = value;

        if (rate <= 0) {
            stop();
            target[property] = value;
            return;
        }

        if (running) {
            return;
        }

        velocity = 0;
        _last = target[property];

        if (_last !== value) {
            start();
        }
    }

    function advance(seconds) {
        //! someone else, e.g. the launcher animation, took over the property
        if (Math.abs(target[property] - _last) > 1e-6) {
            stop();
            return;
        }

        if (rate <= 0) {
            stop();
            target[property] = to;
            return;
        }

        const distance = _last - to;
        const push = (velocity + rate * distance) * seconds;
        const decay = Math.exp(-rate * seconds);
        const next = to + (distance + push) * decay;
        velocity = (velocity - rate * push) * decay;

        if (Math.abs(next - to) < epsilon && Math.abs(velocity) < epsilon * rate) {
            stop();
            target[property] = to;
            return;
        }

        _last = next;
        target[property] = next;
    }

    onRunningChanged: {
        if (!running) {
            velocity = 0;
        }
    }

    //! after a stall the motion resumes where it was, instead of jumping ahead
    onTriggered: advance(frameTime > 0 ? Math.min(frameTime, 0.034) : 1/60)
}
