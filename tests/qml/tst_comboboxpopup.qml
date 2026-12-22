/*
    SPDX-FileCopyrightText: 2026 João V. Waldrich <contact@waldrich.lu>
    SPDX-License-Identifier: GPL-3.0-or-later
*/

// A click opens the list of a ComboBox, and the next one closes it. In Qt 6 `pressed` is read-only:
// writing to it threw an error halfway through the click and the list never opened.

import QtQuick
import QtTest

TestCase {
    id: testCase
    name: "ComboBoxPopup"
    when: windowShown
    visible: true
    width: 300
    height: 300

    function make(file, properties) {
        const component = Qt.createComponent(Qt.resolvedUrl("../../declarativeimports/components/" + file));
        verify(component.status === Component.Ready, component.errorString());
        const control = createTemporaryObject(component, testCase, properties);
        verify(control);
        return control;
    }

    function test_clickOpensAndCloses() {
        const box = make("ComboBox.qml", {width: 200, model: ["One", "Two"]});
        compare(box.popup.visible, false);
        mouseClick(box, 60, box.height / 2);
        compare(box.popup.visible, true);
        mouseClick(box, 60, box.height / 2);
        tryCompare(box.popup, "visible", false);
    }

    function test_menuButtonOpens() {
        const button = make("ComboBoxButton.qml", {width: 200, height: 30, buttonText: "Add", buttonIsTriggeringMenu: true,
                                                   comboBoxTextRole: "name"});
        button.comboBox.model = [{name: "One"}, {name: "Two"}];
        compare(button.comboBox.popup.visible, false);
        mouseClick(button, 40, 15);
        compare(button.comboBox.popup.visible, true);
    }
}
