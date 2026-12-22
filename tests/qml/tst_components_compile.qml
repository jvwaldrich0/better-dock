/*
    SPDX-FileCopyrightText: 2026 Latte Dock contributors
    SPDX-License-Identifier: GPL-2.0-or-later
*/

// ItemDelegate is here because nothing else in the suite ever compiles it -- ComboBox is covered
// by tst_rectangularshadow.

import QtQuick
import QtTest

TestCase {
    id: testCase
    name: "ComponentsCompile"
    when: windowShown
    visible: true
    width: 200
    height: 200

    readonly property string componentsDir: "../../declarativeimports/components/"

    function compileReady(relative) {
        const url = Qt.resolvedUrl(componentsDir + relative);
        const component = Qt.createComponent(url);
        verify(component.status === Component.Ready, relative + " failed to compile: " + component.errorString());
        return component;
    }

    function test_controlsCompile_data() {
        return [
            {tag: "ItemDelegate", file: "ItemDelegate.qml"},
            {tag: "Slider", file: "Slider.qml"}
        ];
    }

    function test_controlsCompile(data) {
        compileReady(data.file);
    }
}
