/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Shapes

import org.kde.plasma.core as PlasmaCore

import "code/Contour.js" as Contour

//! The outline of Dynamic Island, for any screen edge. Notch (pill = 0): flush with the edge, and two
//! small curves outside of the item, the ears, join it to the edge. Pill (pill = 1): four rounded
//! corners. In between the ears shrink away first and then the corners at the edge get round.
Item {
    id: island

    property int location: PlasmaCore.Types.TopEdge
    property real pill: 0
    property real radius: 12
    property real earSize: 8
    property color fillColor: "black"
    property color edgeColor: "transparent"

    //! An end that touches the side of the screen is square
    property bool startIsFree: true
    property bool endIsFree: true

    //! Items that are zoomed, the free side swells around them: [{center, extent, height}] along the length
    property var bumps: []

    readonly property bool isHorizontal: location === PlasmaCore.Types.TopEdge || location === PlasmaCore.Types.BottomEdge
    readonly property real thickness: isHorizontal ? height : width
    readonly property real length: isHorizontal ? width : height

    readonly property real cornerRadius: Math.max(0, Math.min(radius, thickness / 2, length / 2))
    readonly property real ear: Math.max(0, Math.min(earSize, thickness - cornerRadius)) * Math.max(0, 1 - 2 * pill)
    readonly property real edgeRadius: cornerRadius * Math.max(0, 2 * pill - 1)

    //! see Contour.stripes, from the start to the end of the item
    function stripes(width) {
        return Contour.stripes(length, thickness, startIsFree ? cornerRadius : 0, endIsFree ? cornerRadius : 0, bumps, width);
    }

    //! It is drawn as if it hung from the top edge, and turned to face its own
    Shape {
        id: shape
        objectName: "shape"
        anchors.centerIn: parent
        width: island.length
        height: island.thickness
        rotation: {
            switch (island.location) {
            case PlasmaCore.Types.BottomEdge: return 180;
            case PlasmaCore.Types.RightEdge: return 90;
            case PlasmaCore.Types.LeftEdge: return 270;
            default: return 0;
            }
        }
        preferredRendererType: Shape.CurveRenderer

        readonly property bool isMirrored: island.location === PlasmaCore.Types.BottomEdge || island.location === PlasmaCore.Types.LeftEdge
        readonly property bool leftIsFree: isMirrored ? island.endIsFree : island.startIsFree
        readonly property bool rightIsFree: isMirrored ? island.startIsFree : island.endIsFree

        readonly property int turn: island.edgeRadius > 0 ? PathArc.Clockwise : PathArc.Counterclockwise
        readonly property real corner: island.ear + island.edgeRadius
        readonly property real leftCorner: leftIsFree ? corner : 0
        readonly property real rightCorner: rightIsFree ? corner : 0
        readonly property real leftStart: leftIsFree ? island.edgeRadius - island.ear : 0
        readonly property real rightStart: rightIsFree ? island.edgeRadius - island.ear : 0
        readonly property real leftRadius: leftIsFree ? island.cornerRadius : 0
        readonly property real rightRadius: rightIsFree ? island.cornerRadius : 0

        readonly property var outline: {
            var mirrored = isMirrored;
            var bumps = !mirrored ? island.bumps : island.bumps.map(function (b) {
                return {center: width - b.center, extent: b.extent, height: b.height};
            });

            return Contour.outline(width, height, leftRadius, rightRadius, bumps).map(function (p) {
                return Qt.point(p.x, p.y);
            });
        }

        ShapePath {
            fillColor: island.fillColor
            strokeColor: island.edgeColor
            strokeWidth: island.edgeColor.a > 0 ? 1 : -1

            startX: shape.leftStart; startY: 0
            PathLine { x: shape.width - shape.rightStart; y: 0 }
            PathArc { x: shape.width; y: shape.rightCorner; radiusX: shape.rightCorner; radiusY: shape.rightCorner; direction: shape.turn }
            PathLine { x: shape.width; y: shape.height - shape.rightRadius }
            PathPolyline { path: shape.outline }
            PathLine { x: 0; y: shape.leftCorner }
            PathArc { x: shape.leftStart; y: 0; radiusX: shape.leftCorner; radiusY: shape.leftCorner; direction: shape.turn }
        }
    }
}
