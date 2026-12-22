/*
    SPDX-FileCopyrightText: 2016 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick 2.7
import QtQuick.Templates 2.2 as T
import QtQuick.Controls 2.2 as Controls
import QtQuick.Layouts 1.3
import QtQuick.Effects
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami 2.2 as Kirigami

T.ComboBox {
    id: control

    implicitWidth: Math.max(background ? background.implicitWidth : 0,
                            contentItem.implicitWidth + leftPadding + rightPadding) + indicator.implicitWidth + rightPadding
    implicitHeight: 30
    baselineOffset: contentItem.y + contentItem.baselineOffset

    hoverEnabled: true
    topPadding: 4
    leftPadding: 6
    rightPadding: 28
    bottomPadding: 4

    wheelEnabled: false

    property bool hideDisplayText: false
    property bool hideSelectedItemIcon: false

    property bool blankSpaceForEmptyIcons: false
    property bool forcePressed: false
    property bool popUpAlignRight: true
    property bool buttonIsTransparent: false
    property int minimumPopUpWidth: 150
    property int popUpRelativeX: 0
    property int popUpTextHorizontalAlignment: Text.AlignLeft

    property string enabledRole
    property string iconRole
    property string iconToolTipRole
    property string iconOnlyWhenHoveredRole
    property string isSeparatorRole
    property string toolTipRole

    signal iconClicked(int index);

    delegate: ItemDelegate {
        width: control.popup.width
        enabled: !isSeparator && (control.enabledRole.length>0 ? (isArray ? modelData[control.enabledRole] : model[control.enabledRole]) : true)
        text: control.textRole.length>0 ? (isArray ? modelData[control.textRole] : model[control.textRole]) : modelData
        iconSource: control.iconRole.length>0 ? (isArray ? modelData[control.iconRole] : model[control.iconRole]) : ''
        iconToolTip: control.iconToolTipRole.length>0 ? (isArray ? modelData[control.iconToolTipRole] : model[control.iconToolTipRole]) : ''
        iconOnlyWhenHovered: control.iconOnlyWhenHoveredRole.length>0 ? (isArray ? modelData[control.iconOnlyWhenHoveredRole] : model[control.iconOnlyWhenHoveredRole]) : ''
        isSeparator: control.isSeparatorRole.length>0 ? (isArray ? modelData[control.isSeparatorRole] : model[control.isSeparatorRole]) : false
        toolTip: control.toolTipRole.length>0 ? (isArray ? modelData[control.toolTipRole] : model[control.toolTipRole]) : ''

        highlighted: mouseArea.pressed ? listView.currentIndex == index : control.currentIndex == index
        blankSpaceForEmptyIcons: control.blankSpaceForEmptyIcons
        textHorizontalAlignment: popUpTextHorizontalAlignment

        readonly property bool isArray: Array.isArray(control.model)
        property bool separatorVisible: false

        PlasmaComponents.Button {
            id: tooltipBtn
            anchors.fill: parent
            opacity: 0
            Controls.ToolTip.text: parent.toolTip
            Controls.ToolTip.visible: hovered && parent.toolTip !== ''
            visible: parent.toolTip !== ''

            onPressedChanged: {
                if (!pressed) {
                    control.currentIndex = index;
                    control.down = false;
                    control.popup.visible = false;
                }
            }
        }
    }

    opacity: enabled ? 1 : 0.4

    indicator: Kirigami.Icon {
        implicitWidth: 14
        implicitHeight: 14
        x: control.hideDisplayText ? (control.width - width) / 2 : (control.mirrored ? 8 : control.width - width - 8)
        anchors.verticalCenter: parent.verticalCenter
        source: "arrow-down"
        color: control.forcePressed ? Look.accentText : Look.text
        isMask: true
    }

    contentItem: MouseArea {
        id: mouseArea
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        preventStealing: true
        property int indexUnderMouse: -1
        onWheel: (wheel) => {
            if (!control.wheelEnabled) {
                return;
            }

            if (wheel.pixelDelta.y < 0 || wheel.angleDelta.y < 0) {
                control.currentIndex = Math.min(control.currentIndex + 1, delegateModel.count -1);
            } else {
                control.currentIndex = Math.max(control.currentIndex - 1, 0);
            }
            control.activated(control.currentIndex);
        }
        onPressed: onGenericPressed()
        onReleased: onGenericReleased()
        onCanceled: {
            control.down = false;
        }
        onPositionChanged: (mouse) => {
            var pos = listView.mapFromItem(this, mouse.x, mouse.y);
            indexUnderMouse = listView.indexAt(pos.x, pos.y);
            listView.currentIndex = indexUnderMouse;
            control.activated(indexUnderMouse);
        }

        Connections {
            target: popup
            onClosed: {
                control.down = false;
            }
        }

        function onGenericPressed() {
            indexUnderMouse = -1;
            listView.currentIndex = control.highlightedIndex;
            control.down = true;
            control.popup.visible = !control.popup.visible;
        }

        function onGenericReleased() {
            if (!containsMouse && !hiddenTooltipButton.hovered) {
                control.down = false;
                control.popup.visible = false;
            }
            if (indexUnderMouse > -1) {
                control.currentIndex = indexUnderMouse;
            }
        }

        PlasmaComponents.Button {
            id: hiddenTooltipButton
            anchors.fill: parent
            opacity: 0
            visible: control && control.currentIndex>=0 && control.toolTipRole.length>0
            Controls.ToolTip.text: {
                if (!visible) {
                    return "";
                }

                if (typeof control.model.get === "function") {
                    return control.model.get(control.currentIndex)[control.toolTipRole];
                } else {
                    return control.model[control.currentIndex][control.toolTipRole];
                }
            }
            Controls.ToolTip.visible: hovered

            onPressedChanged: {
                if (pressed) {
                    mouseArea.onGenericPressed();
                } else {
                    mouseArea.onGenericReleased();
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            spacing: 0

            anchors {
                leftMargin: control.mirrored ? 28 : 6
                rightMargin: control.mirrored ? 6 : 28
            }

            Kirigami.Icon {
                id: selectedIcon
                implicitWidth: textLabel.height
                implicitHeight: textLabel.height

                source: {
                    if (control
                            && control.currentIndex>=0
                            && control.iconRole.length>0) {

                        if (typeof control.model.get === "function") {
                            return control.model.get(control.currentIndex)[control.iconRole];
                        } else {
                            return control.model[control.currentIndex][control.iconRole];
                        }
                    }

                    return "";
                }

                visible: source !== '' && !control.hideSelectedItemIcon
            }

            Label {
                id: textLabel
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: !selectedIcon.visible && !control.mirrored ? Kirigami.Units.smallSpacing : 0
                Layout.rightMargin: !selectedIcon.visible && control.mirrored ? Kirigami.Units.smallSpacing : 0

                text: control.displayText
                font: control.font
                color: Look.text
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter

                visible: !control.hideDisplayText
            }
        }
    }

    background: Rectangle {
        id: surfaceNormal
        implicitWidth: Kirigami.Units.gridUnit * 6
        radius: Look.buttonRadius
        //! next to a button it is the arrow of that button and has no fill of its own
        color: {
            if (control.hovered || control.popup.visible) {
                return control.forcePressed ? Qt.darker(Look.accent, 1.2) : Look.buttonHover;
            }
            return control.hideDisplayText ? "transparent" : Look.button;
        }
        border.width: control.visualFocus ? 2 : 0
        border.color: Look.accent

        Behavior on color { ColorAnimation { duration: Look.duration } }

        Rectangle {
            visible: control.hideDisplayText && !control.buttonIsTransparent
            width: 1
            height: parent.height - 12
            anchors.verticalCenter: parent.verticalCenter
            color: Look.line
        }

        MouseArea {
            anchors {
                fill: parent
                leftMargin: control.leftPadding
                rightMargin: control.rightPadding
            }
            acceptedButtons: Qt.NoButton
            onWheel: (wheel) => {
                if (!control.wheelEnabled) {
                    return;
                }

                if (wheel.pixelDelta.y < 0 || wheel.angleDelta.y < 0) {
                    control.currentIndex = Math.min(control.currentIndex + 1, delegateModel.count -1);
                } else {
                    control.currentIndex = Math.max(control.currentIndex - 1, 0);
                }
                control.activated(control.currentIndex);
            }
        }
    }

    popup: T.Popup {
        x: {
            if (!control.mirrored) {
                if (popUpRelativeX !== 0) {
                    var adjustedX = exceedsContent && control.popUpAlignRight ? -(width - control.width) : popUpRelativeX;
                    return  adjustedX;
                } else {
                    return 0;
                }
            } else {
                //! mirrored case
                if (exceedsContent && control.popUpAlignRight) {
                    var adjustedX = width - control.width - popUpRelativeX;
                    return  -adjustedX;
                } else {
                    return 0;
                }
            }
        }
        y: control.height + 8
        width: Math.max(control.width, control.minimumPopUpWidth)
        implicitHeight: contentItem.implicitHeight
        topMargin: 6
        bottomMargin: 6

        readonly property bool exceedsContent: control.width < width

        contentItem: ListView {
            id: listView
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex
            highlightRangeMode: ListView.ApplyRange
            highlightMoveDuration: 0
            // HACK: When the ComboBox is not inside a top-level Window, it's Popup does not inherit
            // the LayoutMirroring options. This is a workaround to fix this by enforcing
            // the LayoutMirroring options properly.
            // QTBUG: https://bugreports.qt.io/browse/QTBUG-66446
            LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
            LayoutMirroring.childrenInherit: true
            T.ScrollBar.vertical: Controls.ScrollBar { }

            signal iconClicked(int index);

            onIconClicked: (index) => control.iconClicked(index);
        }
        background: Rectangle {
            id: popupBackground
            anchors {
                fill: parent
                margins: -4
            }
            radius: Look.buttonRadius + 2
            color: "#232326"
            border.color: Look.line

            // RectangularShadow draws the halo itself, so it sits behind the card
            // as a sibling rather than as a layer effect applied over it.
            RectangularShadow {
                anchors.fill: popupBackground
                z: -1
                radius: popupBackground.radius
                blur: 18
                spread: 0
                offset: Qt.point(0, 4)
                color: Qt.rgba(0, 0, 0, 0.6)
            }
        }
    }
}
