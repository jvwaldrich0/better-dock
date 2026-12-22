/*
    SPDX-FileCopyrightText: 2016 Smith AR <audoban@openmailbox.org>
    SPDX-FileCopyrightText: 2016 Michail Vourlakos <mvourlakos@gmail.com>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick 2.7
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Templates 2.15 as T
import QtQuick.Layouts 1.3
import QtQuick.Window 2.2

import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.ksvg 1.0 as KSvg
import org.kde.plasma.components 3.0 as PlasmaComponents

import lu.waldrich.betterdock.core 0.2 as LatteCore
import lu.waldrich.betterdock.components 1.0 as LatteComponents

import "pages" as Pages
import "../controls" as LatteExtraControls
import org.kde.kirigami 2.20 as Kirigami

Loader {
    active: plasmoid && plasmoid.configuration && latteView

    sourceComponent: FocusScope {
        id: dialog
        width: appliedWidth
        height: appliedHeight

        readonly property bool basicLevel: !advancedLevel
        readonly property bool advancedLevel: universalSettings.inAdvancedModeForEditSettings

        readonly property bool inConfigureAppletsMode: universalSettings.inConfigureAppletsMode || !LatteCore.WindowSystem.compositingActive

        //! max size based on screen resolution
        //!    TODO: if we can access availableScreenGeometry.height this can be improved, currently
        //!    we use 100px. or 50px. in order to give space for other views to be shown and to also
        //!    have some space around the settings window
        property int maxHeight: plasmoid.formFactor === PlasmaCore.Types.Horizontal ?
                                    viewConfig.availableScreenGeometry.height - canvasHeadThickness - Kirigami.Units.largeSpacing :
                                    viewConfig.availableScreenGeometry.height - 2 * Kirigami.Units.largeSpacing

        property int maxWidth: 0.6 * latteView.screenGeometry.width

        property int canvasThickness: plasmoid.formFactor === PlasmaCore.Types.Vertical ? latteView.positioner.canvasGeometry.width : latteView.positioner.canvasGeometry.height
        property int canvasHeadThickness: {
            var edgeMargin = latteView.behaveAsPlasmaPanel && latteView.screenEdgeMarginEnabled ? latteView.screenEdgeMargin : 0;
            return Math.max(0,canvasThickness - latteView.maxNormalThickness - Math.max(0,edgeMargin))
        }

        //! propose size based on font size
        property int proposedWidth: 0.82 * proposedHeight + sideBarWidth + 2 * windowFrame.gap
        property int proposedHeight: 36 * defaultFontMetrics.height

        TextMetrics {
            id: defaultFontMetrics
            text: "M"
            font: Kirigami.Theme.defaultFont
        }

        //! chosen size to be applied, if the user has set or not a different scale for the settings window
        property int chosenWidth: userScaleWidth !== 1 ? userScaleWidth * proposedWidth : proposedWidth
        property int chosenHeight: userScaleHeight !== 1 ? userScaleHeight * heightLevel * proposedHeight : heightLevel * proposedHeight

        readonly property int sideBarWidth: 11 * defaultFontMetrics.height
        //! space between the edge of the panel and its contents
        readonly property int panelMargin: 12
        readonly property int panelWidth: appliedWidth - 2 * windowFrame.gap
        //! a page and the cards in it, next to its scroll bar
        readonly property int pageWidth: panelWidth - sideBarWidth - 2 * panelMargin - 10
        readonly property int cardPadding: 14
        readonly property int optionsWidth: pageWidth - 2 * cardPadding
        //! every row has its label and its value in the same place
        readonly property int labelWidth: 0.27 * optionsWidth
        readonly property int valueWidth: 5 * defaultFontMetrics.advanceWidth

        //! user set scales based on its preference, e.g. 96% of the proposed size
        property real userScaleWidth: 1
        property real userScaleHeight: 1

        readonly property real heightLevel: (dialog.advancedLevel ? 100 : 1) //in order to use all available space

        onHeightChanged: viewConfig.syncGeometry();

        //! applied size in order to not be out of boundaries
        //! width can be between 200px - maxWidth
        //! height can be between 400px - maxHeight
        property int appliedWidth: Math.min(maxWidth, Math.max(420, chosenWidth))
        property int appliedHeight: universalSettings.inAdvancedModeForEditSettings ? maxHeight : Math.min(maxHeight, Math.max(400, chosenHeight))

        Layout.minimumWidth: width
        Layout.minimumHeight: height
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true

        readonly property bool viewIsPanel: latteView.type === LatteCore.Types.PanelView

        property bool panelIsVertical: plasmoid.formFactor === PlasmaCore.Types.Vertical
        property int subGroupSpacing: 26

        //! the window has its own dark colors, whatever the Plasma theme is
        Kirigami.Theme.inherit: false
        Kirigami.Theme.textColor: LatteComponents.Look.text
        Kirigami.Theme.disabledTextColor: LatteComponents.Look.subtleText
        Kirigami.Theme.backgroundColor: LatteComponents.Look.window
        Kirigami.Theme.alternateBackgroundColor: LatteComponents.Look.surface
        Kirigami.Theme.highlightColor: LatteComponents.Look.accent
        Kirigami.Theme.highlightedTextColor: LatteComponents.Look.accentText
        Kirigami.Theme.focusColor: LatteComponents.Look.accent
        Kirigami.Theme.hoverColor: LatteComponents.Look.accent

        readonly property Item currentPage: pagesStackView.currentItem

        onAdvancedLevelChanged: {
            //! switch to appearancePage when effectsPage becomes hidden because
            //! advancedLevel was disabled by the user
            if (!advancedLevel && tabBar.currentItem === effectsTabBtn) {
                tabBar.currentIndex = 1;
            }
        }

        Component.onCompleted: {
            updateScales();
        }

        Connections {
            target: latteView.positioner
            onCurrentScreenNameChanged: dialog.updateScales();
        }

        function updateScales() {
            userScaleWidth = universalSettings.screenWidthScale(latteView.positioner.currentScreenName);
            userScaleHeight = universalSettings.screenHeightScale(latteView.positioner.currentScreenName);
        }

        LatteExtraControls.IslandFrame {
            id: windowFrame
            anchors.fill: parent
            Component.onCompleted: viewConfig.updateEffects()

            LatteExtraControls.DragCorner {
                id: dragCorner
            }
        }

        PlasmaComponents.Label{
            anchors.top: parent.top
            anchors.topMargin: windowFrame.gap + 2
            anchors.horizontalCenter: parent.horizontalCenter
            text: dialog.advancedLevel ?
                      i18nc("view settings width scale","Width %1%",userScaleWidth * 100) :
                      i18nc("view settings width scale","Width %1% / Height %2%", userScaleWidth * 100, userScaleHeight * 100)
            visible: dragCorner.isActive
            z: 1
        }

        RowLayout {
            id: content
            anchors.fill: parent
            anchors.margins: windowFrame.gap + dialog.panelMargin
            spacing: dialog.panelMargin

            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Escape) {
                    viewConfig.hideConfigWindow();
                }
            }

            Component.onCompleted: forceActiveFocus();

            ColumnLayout {
                id: sideBar
                Layout.fillHeight: true
                Layout.fillWidth: false
                Layout.preferredWidth: dialog.sideBarWidth - dialog.panelMargin
                spacing: 12

                RowLayout {
                    id: header
                    Layout.margins: 6
                    spacing: 9

                    KSvg.SvgItem{
                        id: trademarkIcon
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28

                        svg: KSvg.Svg{
                            imagePath: universalSettings.trademarkIconPath()
                        }
                    }

                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: "Better Dock"
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15
                        font.weight: Font.DemiBold
                    }
                }

                Column {
                    id: tabBar
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    readonly property int visibleStaticPages: dialog.advancedLevel ? 3 : 2

                    property int currentIndex: 0
                    readonly property Item currentItem: {
                        for (var i = 0; i < children.length; i++) {
                            if (children[i].checked === true) {
                                return children[i];
                            }
                        }
                        return null;
                    }

                    LatteExtraControls.NavigationButton {
                        id: behaviorTabBtn
                        tabIndex: 0
                        iconName: "preferences-system-windows-behavior"
                        text: i18n("Behavior")
                        onCheckedChanged: {
                            if (checked && pagesStackView && pagesStackView.depth > 0 && pagesStackView.currentItem !== behaviorPage) {
                                pagesStackView.forwardSliding = true;
                                pagesStackView.replace(pagesStackView.currentItem, behaviorPage);
                            }
                        }
    
                        Connections {
                            target: viewConfig
                            onIsReadyChanged: {
                                if (viewConfig.isReady) {
                                    tabBar.currentIndex = 0;
                                }
                            }
                        }
                    }
    
                    LatteExtraControls.NavigationButton {
                        id: appearanceTabBtn
                        tabIndex: 1
                        iconName: "preferences-desktop-theme-global"
                        text: i18n("Appearance")
                        onCheckedChanged: {
                            if (checked && pagesStackView && pagesStackView.depth > 0 && pagesStackView.currentItem !== appearancePage) {
                                pagesStackView.forwardSliding = (pagesStackView.currentItem && pagesStackView.currentItem.pageIndex > 1);
                                pagesStackView.replace(pagesStackView.currentItem, appearancePage);
                            }
                        }
                    }
                    LatteExtraControls.NavigationButton {
                        id: effectsTabBtn
                        tabIndex: 2
                        iconName: "preferences-desktop-effects"
                        text: i18n("Effects")
                        shown: dialog.advancedLevel
    
                        onCheckedChanged: {
                            if (checked && pagesStackView && pagesStackView.depth > 0 && pagesStackView.currentItem !== effectsPage) {
                                pagesStackView.forwardSliding = (pagesStackView.currentItem && pagesStackView.currentItem.pageIndex > 2);
                                pagesStackView.replace(pagesStackView.currentItem, effectsPage);
                            }
                        }
                    }
    
                    Repeater {
                        id: tasksTabButtonRepeater
                        model: latteView.extendedInterface.latteTasksModel
    
                        LatteExtraControls.NavigationButton {
                            tabIndex: 3 + index
                            iconName: "preferences-system-windows"
                            text: index >= 1 ? i18nc("tasks header and index","Tasks <%1>", index+1) : i18n("Tasks")
                            onCheckedChanged: {
                                if (checked && pagesStackView && pagesStackView.depth > 0 && pagesStackView.currentItem !== tasksRepeater.itemAt(index)) {
                                    pagesStackView.forwardSliding = (pagesStackView.currentItem && pagesStackView.currentItem.pageIndex > (tabBar.visibleStaticPages + index));
                                    pagesStackView.replace(pagesStackView.currentItem, tasksRepeater.itemAt(index));
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    id: advancedSettings
                    Layout.fillWidth: true
                    Layout.margins: 8

                    PlasmaComponents.Label {
                        id: advancedLbl
                        Layout.fillWidth: true
                        //! TODO: the term here is not accurate because the expert settings mode
                        //! is used currently. In the future this term will be rethought if
                        //! it must remain or be changed
                        text: i18nc("advanced settings", "Advanced")
                        elide: Text.ElideRight

                        MouseArea {
                            id: advancedMouseArea
                            anchors.fill: parent
                            onClicked: advancedSwitch.checked = !advancedSwitch.checked
                        }
                    }

                    LatteComponents.Switch {
                        id: advancedSwitch
                        checked: universalSettings.inAdvancedModeForEditSettings && viewConfig.isReady

                        onCheckedChanged: {
                            if (viewConfig.isReady) {
                                universalSettings.inAdvancedModeForEditSettings = checked;
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                id: pageColumn
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                RowLayout {
                    id: pageHeader
                    Layout.fillWidth: true
                    Layout.rightMargin: 10

                    PlasmaComponents.Label {
                        id: pageTitle
                        Layout.fillWidth: true
                        Layout.leftMargin: 4
                        text: tabBar.currentItem ? tabBar.currentItem.text : ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.5
                        font.weight: Font.DemiBold
                    }

                    LatteComponents.Button {
                        id: pinButton
                        icon.name: "window-pin"
                        checkable: true
                        isGhost: true
                        Accessible.name: i18n("Keep this window open")
                        QQC2.ToolTip.text: i18n("Keep this window open")
                        QQC2.ToolTip.visible: hovered

                        onClicked: {
                            plasmoid.configuration.configurationSticker = checked
                            viewConfig.setSticker(checked)
                        }

                        Component.onCompleted: {
                            checked = plasmoid.configuration.configurationSticker
                            viewConfig.setSticker(plasmoid.configuration.configurationSticker)
                        }
                    }
                }

                Item {
                    id: pagesBackground
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    QQC2.ScrollView {
                        id: scrollArea

                        anchors.fill: parent
                        //! a StackView has no implicit size, without these nothing would scroll
                        contentWidth: pagesStackView.width
                        contentHeight: pagesStackView.height
                        //! the pages already leave room for the scroll bar
                        rightPadding: 0
                        QQC2.ScrollBar.vertical: T.ScrollBar {
                            parent: scrollArea
                            x: scrollArea.width - width
                            height: scrollArea.height
                            width: 6
                            visible: size < 1
                            minimumSize: 0.1
                            contentItem: Rectangle {
                                radius: width / 2
                                color: LatteComponents.Look.subtleText
                                opacity: parent.pressed || parent.hovered ? 1 : 0.5
                            }
                        }
                        QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

                        QQC2.StackView {
                            id: pagesStackView
                            width: currentItem ? currentItem.width : 0
                            height: currentItem ? currentItem.height : 0

                            property bool forwardSliding: true

                            //! the pages travel the width of the background behind this stack; the
                            //! stack's own width follows whatever page it happens to hold
                            replaceEnter: LatteExtraControls.SlidingReplaceTransition {
                                entering: true
                                forward: pagesStackView.forwardSliding
                                slideWidth: pagesBackground.width
                            }

                            replaceExit: LatteExtraControls.SlidingReplaceTransition {
                                entering: false
                                forward: pagesStackView.forwardSliding
                                slideWidth: pagesBackground.width
                            }

                            onDepthChanged:  {
                                if (depth === 0) {
                                    pagesStackView.forwardSliding = true;
                                    push(behaviorPage);
                                }
                            }
                        }
                    }

                    Item {
                        id:hiddenPages
                        anchors.fill: parent
                        visible: false

                        Pages.BehaviorConfig {
                            id: behaviorPage
                            readonly property int pageIndex:0

                            Component.onCompleted: {
                                pagesStackView.push(behaviorPage);
                            }
                        }

                        Pages.AppearanceConfig {
                            id: appearancePage
                            readonly property int pageIndex:1
                        }

                        Pages.EffectsConfig {
                            id: effectsPage
                            readonly property int pageIndex:2
                        }

                        Repeater {
                            id: tasksRepeater
                            model: plasmoid && plasmoid.configuration && latteView ? latteView.extendedInterface.latteTasksModel : 0

                            Pages.TasksConfig {
                                readonly property int pageIndex: tabBar.visibleStaticPages+index
                            }
                        }
                    }
                }

                RowLayout {
                    id: actionButtons
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter

                    Layout.rightMargin: 10
                    spacing: 8

                    LatteComponents.ComboBoxButton {
                        id: actionsComboBtn
                        Layout.fillWidth: true
                        implicitWidth: removeView.implicitWidth
                        implicitHeight: removeView.implicitHeight

                        buttonEnabled: true
                        buttonIsTriggeringMenu: true
                        buttonText: i18n("Add...")
                        buttonIconSource: "list-add"
                        buttonToolTip: i18n("Add new docks and panels from various templates")

                        comboBoxEnabled: true
                        comboBoxBlankSpaceForEmptyIcons: true
                        comboBoxPopUpAlignRight: Qt.application.layoutDirection === Qt.RightToLeft
                        comboBoxEnabledRole: "enabled"
                        comboBoxTextRole: "name"
                        comboBoxIconRole: "icon"
                        comboBoxIsSeparatorRole: "isSeparator"
                        comboBoxMinimumPopUpWidth: actionsModel.count > 1 ? dialog.width / 2 : 150

                        property var centralLayoutsNames: []

                        Component.onCompleted: {
                            comboBox.model = actionsModel;
                        }

                        ListModel {
                            id: actionsModel
                        }

                        Connections{
                            target: actionsComboBtn.comboBox

                            Component.onCompleted:actionsComboBtn.updateModel();

                            function onActivated(index) {
                                var item = actionsModel.get(index);

                                if (item && item.actionId === "add:") {
                                    latteView.newView(item.templateId);
                                } else if (item && item.actionId === "duplicate:") {
                                    latteView.duplicateView();
                                }

                                actionsComboBtn.comboBox.currentIndex = -1;
                            }

                            onEnabledChanged: {
                                if (enabled) {
                                    actionsComboBtn.updateModel();
                                } else {
                                    actionsComboBtn.emptyModel();
                                }
                            }
                        }

                        Connections{
                            target: viewConfig
                            onIsReadyChanged: {
                                if (viewConfig.isReady) {
                                    actionsComboBtn.updateModel();
                                }
                            }
                        }

                        Connections{
                            target: latteView
                            onTypeChanged: actionsComboBtn.updateDuplicateText();
                        }

                        Connections {
                            target: layoutsManager
                            onViewTemplatesChanged: actionsComboBtn.updateModel();
                        }

                        function updateModel() {
                            actionsModel.clear();

                            var duplicate = {actionId: 'duplicate:', enabled: true, name: '', icon: 'edit-copy'};
                            actionsModel.append(duplicate);
                            updateDuplicateText();

                            var separator = {isSeparator: true};
                            actionsModel.append(separator);

                            var viewTemplateIds = layoutsManager.viewTemplateIds();
                            var viewTemplateNames = layoutsManager.viewTemplateNames();

                            for(var i=viewTemplateIds.length-1; i>=0; --i) {
                                //! add view templates on reverse
                                var viewtemplate = {
                                    actionId: 'add:',
                                    enabled: true,
                                    templateId: viewTemplateIds[i],
                                    name: viewTemplateNames[i],
                                    icon: 'list-add'
                                };
                                actionsModel.append(viewtemplate);
                            }

                            actionsComboBtn.comboBox.currentIndex = -1;
                        }

                        function emptyModel() {
                            actionsModel.clear();
                            actionsComboBtn.comboBox.currentIndex = -1;
                        }

                        function updateDuplicateText() {
                            for (var i=0; i<actionsModel.count; ++i) {
                                var item = actionsModel.get(i);
                                if (item.actionId === "duplicate:") {
                                    var duplicateText = latteView.type === LatteCore.Types.DockView ? i18n("Duplicate Dock") : i18n("Duplicate Panel")
                                    item.name = duplicateText;
                                    break;
                                }
                            }
                        }

                    }

                    LatteComponents.Button {
                        id: removeView
                        Layout.fillWidth: true
                        enabled: dialog.advancedLevel
                        text: i18n("Remove")
                        icon.name: "delete"
                        opacity: enabled ? 1 : 0
                        QQC2.ToolTip.text: i18n("Remove current dock")
                        QQC2.ToolTip.visible: hovered

                        onClicked: latteView.removeView()
                    }

                    LatteComponents.Button {
                        id: closeButton
                        Layout.fillWidth: true

                        text: i18n("Close")
                        icon.name: "dialog-close"
                        QQC2.ToolTip.text: i18n("Close settings window")
                        QQC2.ToolTip.visible: hovered

                        onClicked: viewConfig.hideConfigWindow();
                    }
                }
            }
        }
    }
}
