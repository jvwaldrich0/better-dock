// Renders Latte's real lu.waldrich.betterdock.components.GlowPoint.
import QtQuick
import lu.waldrich.betterdock.components 1.0 as LatteComponents

Item {
    width: 256; height: 256
    LatteComponents.GlowPoint {
        anchors.centerIn: parent
        width: 48; height: 48
        size: 24
        basicColor: "cyan"
        showGlow: true
    }
}
