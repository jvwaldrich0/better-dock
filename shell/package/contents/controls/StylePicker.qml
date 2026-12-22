/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import lu.waldrich.betterdock.components 1.0 as LatteComponents

import "code/DockStyle.js" as DockStyle

//! Picks the background of the dock from drawings of it, and its color
ColumnLayout {
    id: picker
    spacing: 12

    readonly property var configuration: plasmoid.configuration
    readonly property int style: configuration.backgroundStyle
    readonly property bool isStyled: style !== DockStyle.THEME

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Repeater {
            model: [
                { style: DockStyle.THEME, name: i18nc("background style", "Plasma theme"), tip: i18n("The panel background of the Plasma theme") },
                { style: DockStyle.NOTCH, name: i18nc("background style", "Notch"), tip: i18n("Joined to the screen edge, like the notch of Dynamic Island") },
                { style: DockStyle.ISLAND, name: i18nc("background style", "Island"), tip: i18n("A floating pill, like Dynamic Island") }
            ]

            QQC2.AbstractButton {
                id: card
                required property var modelData
                readonly property bool isCurrent: picker.style === modelData.style

                objectName: "style" + modelData.style
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.preferredHeight: 92
                hoverEnabled: true

                text: modelData.name
                Accessible.role: Accessible.RadioButton
                Accessible.checked: isCurrent
                QQC2.ToolTip.text: modelData.tip
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay

                onClicked: DockStyle.apply(picker.configuration, modelData.style)

                background: Rectangle {
                    radius: 11
                    color: card.hovered ? LatteComponents.Look.buttonHover : LatteComponents.Look.button
                    border.width: card.isCurrent || card.visualFocus ? 2 : 0
                    border.color: LatteComponents.Look.accent
                    Behavior on color { ColorAnimation { duration: LatteComponents.Look.duration } }
                }

                contentItem: Item {
                    //! a small screen with the dock at the bottom of it
                    Rectangle {
                        id: screen
                        anchors.top: parent.top
                        anchors.topMargin: 8
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width - 20
                        height: 48
                        radius: 6
                        clip: true
                        gradient: Gradient {
                            GradientStop { position: 0; color: "#2f6f8f" }
                            GradientStop { position: 1; color: "#7fa3ac" }
                        }

                        Rectangle {
                            visible: card.modelData.style === DockStyle.THEME
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width * 0.62
                            height: 16
                            radius: 2
                            color: "#e02a2e32"
                            border.width: 1
                            border.color: "#40ffffff"
                        }

                        LatteComponents.IslandShape {
                            id: drawing
                            visible: card.modelData.style !== DockStyle.THEME
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: pill > 0 ? 5 : 0
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width * 0.62
                            height: 18
                            location: PlasmaCore.Types.BottomEdge
                            pill: card.modelData.style === DockStyle.ISLAND ? 1 : 0
                            radius: pill > 0 ? 9 : 7
                            earSize: 5
                            fillColor: picker.configuration.backgroundStyleColor
                        }

                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: card.modelData.style === DockStyle.ISLAND ? 10 : 4
                            spacing: 4
                            Repeater {
                                model: ["#30d158", "#ff9f0a", "#0a84ff", "#ff375f"]
                                Rectangle {
                                    required property string modelData
                                    width: 8; height: 8; radius: 2.5
                                    color: modelData
                                }
                            }
                        }
                    }

                    PlasmaComponents.Label {
                        anchors.top: screen.bottom
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width - 8
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: card.text
                        elide: Text.ElideRight
                        color: LatteComponents.Look.text
                        font.weight: card.isCurrent ? Font.DemiBold : Font.Normal
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: picker.isStyled
        spacing: 8

        PlasmaComponents.Label {
            Layout.preferredWidth: dialog.labelWidth
            text: i18n("Color")
        }

        Repeater {
            model: LatteComponents.Look.backgrounds

            Swatch {
                required property string modelData
                objectName: "color" + modelData
                color: modelData
                isCurrent: Qt.colorEqual(picker.configuration.backgroundStyleColor, modelData)
                onClicked: picker.configuration.backgroundStyleColor = modelData
            }
        }

        Swatch {
            id: ownColor
            readonly property string current: picker.configuration.backgroundStyleColor
            isCurrent: LatteComponents.Look.backgrounds.every(c => !Qt.colorEqual(c, current))
            color: isCurrent ? current : LatteComponents.Look.button
            text: "+"
            QQC2.ToolTip.text: i18n("Choose another color")
            QQC2.ToolTip.visible: hovered
            onClicked: {
                viewConfig.setSticker(true);
                colorDialogLoader.active = true;
            }

            Loader {
                id: colorDialogLoader
                active: false
                sourceComponent: ColorDialog {
                    title: i18n("Color of the dock")

                    function close() {
                        colorDialogLoader.active = false;
                        viewConfig.setSticker(picker.configuration.configurationSticker);
                    }

                    onAccepted: {
                        picker.configuration.backgroundStyleColor = String(selectedColor);
                        Qt.callLater(close);
                    }
                    onRejected: Qt.callLater(close)
                    Component.onCompleted: {
                        selectedColor = picker.configuration.backgroundStyleColor;
                        open();
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: picker.style === DockStyle.NOTCH

        PlasmaComponents.Label {
            Layout.preferredWidth: dialog.labelWidth
            text: i18nc("curves that join the notch to the screen edge", "Curves")
        }

        LatteComponents.Slider {
            id: earSlider
            objectName: "earSlider"
            Layout.fillWidth: true
            from: 0
            to: 32
            stepSize: 1
            wheelEnabled: false
            value: picker.configuration.notchEarSize
            onValueChanged: picker.configuration.notchEarSize = Math.round(value)
        }

        PlasmaComponents.Label {
            Layout.preferredWidth: dialog.valueWidth
            horizontalAlignment: Text.AlignRight
            text: i18nc("number in pixels, e.g. 12 px.", "%1 px.", Math.round(earSlider.value))
        }
    }
}
