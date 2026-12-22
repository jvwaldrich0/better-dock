add_definitions(-DTRANSLATION_DOMAIN=\"plasma_containmentactions_betterdockcontextmenu\")

set(contextmenu_SRCS
    generictools.cpp
    layoutmenuitemwidget.cpp
    menu.cpp
)

add_library(plasma_containmentactions_betterdockcontextmenu MODULE ${contextmenu_SRCS})

# KF6 derives a plugin's id from its file name (not the embedded KPlugin/Id), so the library must be
# named after the id the configs reference (lu.waldrich.betterdock.contextmenu); otherwise libplasma's
# lookup-by-id fails and the right-click menu never loads.
set_target_properties(plasma_containmentactions_betterdockcontextmenu PROPERTIES
                      OUTPUT_NAME lu.waldrich.betterdock.contextmenu)

target_link_libraries(plasma_containmentactions_betterdockcontextmenu
                        Qt6::DBus
                        Qt6::Widgets
                        KF6::I18n
                        KF6::XmlGui
                        Plasma::Plasma)

install(TARGETS plasma_containmentactions_betterdockcontextmenu DESTINATION ${KDE_INSTALL_PLUGINDIR}/plasma/containmentactions)
