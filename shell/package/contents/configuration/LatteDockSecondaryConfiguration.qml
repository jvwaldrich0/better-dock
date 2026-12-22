/*
    SPDX-FileCopyrightText: 2016 Smith AR <audoban@openmailbox.org>
    SPDX-FileCopyrightText: 2016 Michail Vourlakos <mvourlakos@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick 2.7
import QtQuick.Layouts 1.3
import QtQuick.Window 2.2

import org.kde.plasma.core 2.0 as PlasmaCore

import "../controls" as LatteExtraControls

Loader {
    active: plasmoid && plasmoid.configuration && latteView

    sourceComponent: FocusScope {
        id: dialog

        width: typeSettings.width + 2 * (backgroundFrame.gap + 12)
        height: typeSettings.height + 2 * (backgroundFrame.gap + 12)

        readonly property int optionsWidth: width
        readonly property int cardPadding: 0
        Layout.minimumWidth: width
        Layout.minimumHeight: height
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true

        property bool panelIsVertical: plasmoid.formFactor === PlasmaCore.Types.Vertical

        LatteExtraControls.IslandFrame {
            id: backgroundFrame
            anchors.fill: parent
            Component.onCompleted: viewConfig.updateEffects()
        }

        LatteExtraControls.TypeSelection{
            id: typeSettings
            anchors.centerIn: parent

            Component.onCompleted: forceActiveFocus();

            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Escape) {
                    primaryConfigView.hideConfigWindow();
                }
            }
        }
    }
}
