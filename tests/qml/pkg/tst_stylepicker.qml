/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-2.0-or-later
*/

// The background picker of the Edit Dock window, driven with real clicks.
import QtQuick
import QtTest
import Stage 1.0

TestCase {
    id: root
    name: "StylePicker"
    when: windowShown
    visible: true
    width: 460
    height: 260

    readonly property url targetUrl: Stage.share("plasma/shells/lu.waldrich.betterdock.shell/contents/controls/StylePicker.qml")

    QtObject {
        id: plasmoid
        property QtObject configuration: QtObject {
            property int backgroundStyle: 0
            property color backgroundStyleColor: "#000000"
            property string themeBackgroundOptions: ""
            property int notchEarSize: 14
            property bool useThemePanel: true
            property int panelSize: 100
            property int backgroundRadius: -1
            property int screenEdgeMargin: 0
            property bool configurationSticker: false
        }
    }

    QtObject {
        id: dialog
        property int labelWidth: 90
        property int valueWidth: 50
    }

    QtObject {
        id: viewConfig
        function setSticker(value) {}
    }

    function i18n() { return arguments[0]; }
    function i18nc() { return arguments[1]; }

    function init() {
        plasmoid.configuration.backgroundStyle = 0;
        plasmoid.configuration.backgroundStyleColor = "#000000";
        plasmoid.configuration.notchEarSize = 14;
    }

    function make() {
        const c = Qt.createComponent(targetUrl);
        verify(c.status === Component.Ready, "compile failed: " + c.errorString());
        const picker = createTemporaryObject(c, root, {width: 440});
        verify(picker, "instantiate failed");
        waitForRendering(picker);
        return picker;
    }

    function click(picker, name) {
        const item = findChild(picker, name);
        verify(item, name + " not found");
        tryVerify(function () { return item.visible && item.width > 0; }, 2000, name + " is not shown");
        mouseClick(item);
    }

    function test_cardsChangeTheBackground() {
        const picker = make();
        verify(!findChild(picker, "color#1c1c1e").visible, "the theme has its own colors");

        click(picker, "style1");
        compare(plasmoid.configuration.backgroundStyle, 1);
        verify(findChild(picker, "earSlider").visible);

        click(picker, "style2");
        compare(plasmoid.configuration.backgroundStyle, 2);
        verify(!findChild(picker, "earSlider").visible, "an island has no curves at the edge");

        click(picker, "style0");
        compare(plasmoid.configuration.backgroundStyle, 0);
    }

    function test_swatchesChangeTheColor() {
        const picker = make();
        click(picker, "style2");
        click(picker, "color#1c1c1e");
        verify(Qt.colorEqual(plasmoid.configuration.backgroundStyleColor, "#1c1c1e"));
        verify(findChild(picker, "color#1c1c1e").isCurrent);
        verify(!findChild(picker, "color#000000").isCurrent);
    }

    function test_sliderChangesTheCurves() {
        const picker = make();
        click(picker, "style1");
        const slider = findChild(picker, "earSlider");
        compare(slider.value, 14);
        slider.value = 20;
        compare(plasmoid.configuration.notchEarSize, 20);
    }
}
