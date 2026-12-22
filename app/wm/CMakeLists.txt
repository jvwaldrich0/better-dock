if(HAVE_X11)
    list(APPEND betterdock-app_SRCS ${CMAKE_CURRENT_SOURCE_DIR}/xwindowinterface.cpp)
endif()

set(betterdock-app_SRCS
    ${betterdock-app_SRCS}
    ${CMAKE_CURRENT_SOURCE_DIR}/abstractwindowinterface.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/schemecolors.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/waylandinterface.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/waylandlayershell.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/windowinfowrap.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/tasktools.cpp
    PARENT_SCOPE
)
