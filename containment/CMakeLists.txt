add_definitions(-DTRANSLATION_DOMAIN=\"plasma_applet_lu.waldrich.betterdock.containment\")

plasma_install_package(package lu.waldrich.betterdock.containment)

set(containment_SRCS
    plugin/lattetypes.h
    plugin/types.cpp
    plugin/layoutmanager.cpp
    plugin/lattecontainmentplugin.cpp
)

add_library(lattecontainmentplugin SHARED ${containment_SRCS})

target_link_libraries(lattecontainmentplugin
                      Qt6::Core
                      Qt6::Qml
                      Qt6::Quick
                      KF6::ConfigQml  # KF5::Declarative -> KF6::ConfigQml (ConfigPropertyMap); carries the QML engine setup
                      Plasma::Plasma
                      KF6::Svg
                      Plasma::PlasmaQuick)

install(TARGETS lattecontainmentplugin DESTINATION ${KDE_INSTALL_QMLDIR}/lu/waldrich/betterdock/private/containment)
install(FILES plugin/qmldir DESTINATION ${KDE_INSTALL_QMLDIR}/lu/waldrich/betterdock/private/containment)
