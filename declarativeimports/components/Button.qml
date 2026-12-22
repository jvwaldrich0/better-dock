/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T

import org.kde.kirigami as Kirigami

T.Button {
    id: control

    //! no fill until the pointer is over it
    property bool isGhost: false

    implicitWidth: Math.ceil(contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(30, Math.ceil(contentItem.implicitHeight + topPadding + bottomPadding))

    leftPadding: 10
    rightPadding: 10
    topPadding: 5
    bottomPadding: 5
    hoverEnabled: true
    opacity: enabled ? 1 : 0.4

    readonly property color contentColor: checked ? Look.accentText : Look.text

    contentItem: Item {
        implicitWidth: row.implicitWidth
        implicitHeight: row.implicitHeight

        RowLayout {
            id: row
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width)
            spacing: 6

            Kirigami.Icon {
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                visible: control.icon.name !== ""
                source: control.icon.name
                color: control.contentColor
                isMask: true
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: control.text
                textFormat: Text.PlainText
                font: control.font
                color: control.contentColor
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    background: Rectangle {
        radius: Look.buttonRadius
        color: {
            if (control.checked) {
                return control.down ? Qt.darker(Look.accent, 1.2) : Look.accent;
            }
            if (control.down || control.hovered) {
                return Look.buttonHover;
            }
            return control.isGhost ? "transparent" : Look.button;
        }
        border.width: control.visualFocus ? 2 : 0
        border.color: control.checked ? Look.text : Look.accent

        Behavior on color { ColorAnimation { duration: Look.duration } }
    }
}
