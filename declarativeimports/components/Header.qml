/*
    SPDX-FileCopyrightText: 2019 Michail Vourlakos <mvourlakos@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts 1.3

import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kirigami 2.20 as Kirigami

PlasmaComponents.Label {
    id: header
    Layout.alignment: Qt.AlignLeft
    Layout.leftMargin: 4
    Layout.bottomMargin: hasCard ? card.gap + 6 : 0
    color: Look.text
    opacity: enabled ? 1 : 0.4
    font.weight: Font.DemiBold
    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.05

    //! the options that follow it in its section are shown in a card
    property bool hasCard: true

    SectionCard {
        id: card
        header: header
        visible: header.hasCard
        opacity: 1 / Math.max(0.1, header.opacity)
    }
}
