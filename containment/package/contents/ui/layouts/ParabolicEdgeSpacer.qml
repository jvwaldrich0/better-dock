/*
    SPDX-FileCopyrightText: 2022 Michail Vourlakos <mvourlakos@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick 2.7
import lu.waldrich.betterdock.core 0.2 as LatteCore
import lu.waldrich.betterdock.components 1.0 as LatteComponents

Item {
    id: edgeSpacer
    width: length
    height: length

    readonly property bool isParabolicEdgeSpacer: true
    readonly property bool isHidden: true

    readonly property bool isAutoFillApplet: false
    readonly property bool isInternalViewSplitter: false
    readonly property bool isPlaceHolder: false
    readonly property bool isTailSpacer: index < parent.beginIndex
    readonly property bool isHeadSpacer: index >= parent.beginIndex

    readonly property int hiddenItemsCount: (parabolic.spread - 1)/2

    property int index: -1
    property real length: 0

    LatteComponents.SmoothFollower {
        id: lengthFollower
        target: edgeSpacer
        property: "length"
        rate: parabolic.followRate
        epsilon: 0.05
    }

    function updateScale(istail, newScales) {
        var nextFactor = 0;
        for (var i=0; i<hiddenItemsCount; ++i) {
            if (i<newScales.length) {
                nextFactor += (newScales[i] - 1);
            }
        }

        lengthFollower.follow(nextFactor * metrics.totals.length);
    }

    function sltUpdateLowerItemScale(delegateIndex, newScales) {
        if (!isTailSpacer || delegateIndex !== index) {
            return;
        }

        if (myView.alignment === LatteCore.Types.Center || myView.alignment === LatteCore.Types.Justify) {
            updateScale(isTailSpacer, newScales);
        } else {
            lengthFollower.follow(0);
        }

        //! clear side neighbours
        parabolic.sglUpdateLowerItemScale(index - 1, [1]);
    }

    function sltUpdateHigherItemScale(delegateIndex, newScales) {
        if (!isHeadSpacer || delegateIndex !== index) {
            return;
        }

        if (myView.alignment === LatteCore.Types.Center || myView.alignment === LatteCore.Types.Justify) {
            updateScale(isHeadSpacer, newScales);
        } else {
            lengthFollower.follow(0);
        }

        //! clear side neighbours
        parabolic.sglUpdateHigherItemScale(index + 1, [1]);
    }

    function sltClearZoom(){
        lengthFollower.follow(0);
    }

    Component.onCompleted: {
        parabolic.sglClearZoom.connect(sltClearZoom);
        parabolic.sglUpdateLowerItemScale.connect(sltUpdateLowerItemScale);
        parabolic.sglUpdateHigherItemScale.connect(sltUpdateHigherItemScale);
    }

    Component.onDestruction: {
        parabolic.sglClearZoom.disconnect(sltClearZoom);
        parabolic.sglUpdateLowerItemScale.disconnect(sltUpdateLowerItemScale);
        parabolic.sglUpdateHigherItemScale.disconnect(sltUpdateHigherItemScale);
    }

    Loader{
        anchors.fill: parent
        active: debug.spacersEnabled

        sourceComponent: Rectangle{
            color: "#44ff0000"
            border.width: 1
            border.color: "red"
        }
    }
}
