include(ECMInstallIcons)

ecm_install_icons(ICONS
    16-apps-betterdock.svg
    22-apps-betterdock.svg
    24-apps-betterdock.svg
    32-apps-betterdock.svg
    48-apps-betterdock.svg
    sc-apps-betterdock.svg
THEME hicolor
DESTINATION ${KDE_INSTALL_ICONDIR})

install(FILES lu.waldrich.betterdock.plasmoid.svg DESTINATION ${KDE_INSTALL_ICONDIR}/breeze/applets/256)
