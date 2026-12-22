/*
    SPDX-FileCopyrightText: 2021 Michail Vourlakos <mvourlakos@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick 2.7
import org.kde.plasma.core 2.0 as PlasmaCore
import lu.waldrich.betterdock.components 1.0 as LatteComponents

//! The corner of the window that resizes it, an arc that follows the rounded edge of the panel
Item {
    id: _corner
    width: 30
    height: 30
    anchors.top: parent.top
    anchors.left: atRight ? undefined : parent.left
    anchors.right: atRight ? parent.right : undefined
    clip: true

    readonly property bool atRight: plasmoid.location === PlasmaCore.Types.LeftEdge
    readonly property alias isActive: resizeWindowMouseArea.isActive

    Rectangle {
        x: _corner.atRight ? _corner.width - width : 0
        width: 80
        height: 80
        radius: LatteComponents.Look.windowRadius
        color: "transparent"
        border.width: 3
        border.color: resizeWindowMouseArea.isActive ? LatteComponents.Look.accent : LatteComponents.Look.text
        opacity: resizeWindowMouseArea.isActive ? 1 : 0.18

        Behavior on opacity { NumberAnimation { duration: LatteComponents.Look.duration } }
    }

    MouseArea {
        id: resizeWindowMouseArea
        anchors.fill: parent
        hoverEnabled: true

        cursorShape: plasmoid.location === PlasmaCore.Types.LeftEdge ? Qt.SizeBDiagCursor : Qt.SizeFDiagCursor

        readonly property bool isActive: containsMouse || pressed

        property bool initialized: false
        property int initGlobalX: 0
        property int initGlobalY: 0
        property int initWidth: 100
        property int initHeight: 100
        property real initScaleWidth: 1
        property real initScaleHeight: 1

        property int curGlobalX: 0
        property int curGlobalY: 0

        onPressed: (mouse) => {
            if (pressed) {
                var pos = mapToItem(dialog, mouse.x, mouse.y);
                initGlobalX = viewConfig.x + pos.x;
                initGlobalY = viewConfig.y + pos.y;

                initWidth = dialog.width;
                initHeight = dialog.height;
                initScaleWidth = dialog.userScaleWidth;
                initScaleHeight = dialog.userScaleHeight;
                initialized = true;
            }
        }

        onPositionChanged: (mouse) => {
            if (pressed && initialized) {
                var pos = mapToItem(dialog, mouse.x, mouse.y);
                curGlobalX = viewConfig.x + pos.x;
                curGlobalY = viewConfig.y + pos.y;

                var differX = 0;

                if (plasmoid.location !== PlasmaCore.Types.LeftEdge) {
                    differX = initGlobalX - curGlobalX;
                } else {
                    differX = curGlobalX - initGlobalX;
                }

                //! In normal settings mode for horizontal View when dragging the corner the length must be increased two times
                //! in order to be in the exact position when finished
                var percentXMultiplier = (!dialog.advancedLevel && plasmoid.formFactor===PlasmaCore.Types.Horizontal ? 2 : 1);

                var percentX = percentXMultiplier * (differX / initWidth);
                var newScaleWidth = Math.max(0.35, initScaleWidth + (percentX*initScaleWidth)).toFixed(3);

                var newScaleHeight = dialog.userScaleHeight;

                if (!dialog.advancedLevel) {
                    var differY = 0;

                    if (plasmoid.location !== PlasmaCore.Types.LeftEdge) {
                        if (plasmoid.location === PlasmaCore.Types.TopEdge) {
                            differY = curGlobalY - initGlobalY;
                        } else {
                            differY = initGlobalY - curGlobalY;
                        }
                    } else {
                        differY = initGlobalY - curGlobalY;
                    }

                    var percentYMultiplier = (!dialog.advancedLevel && plasmoid.formFactor===PlasmaCore.Types.Vertical ? 2 : 1);
                    var percentY = percentYMultiplier * (differY / initHeight);
                    newScaleHeight = Math.max(0.5, initScaleHeight + (percentY*initScaleHeight)).toFixed(3);
                }

                universalSettings.setScreenScales(latteView.positioner.currentScreenName, newScaleWidth, newScaleHeight);
                dialog.userScaleWidth = newScaleWidth;
                dialog.userScaleHeight = newScaleHeight;
                viewConfig.syncGeometry();
            } else if (!pressed) {
                initialized = false;
            }
        }

        onReleased: {
            initialized = false;
        }

        onDoubleClicked: {
            dialog.userScaleWidth = 1;
            dialog.userScaleHeight = 1;
            universalSettings.setScreenScales(latteView.positioner.currentScreenName, 1, 1);
            viewConfig.syncGeometry();
        }
    }
}
