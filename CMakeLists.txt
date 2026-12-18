cmake_minimum_required(VERSION 3.22)
project(peekbar VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
include(GNUInstallDirs)
find_package(Qt6 6.7 REQUIRED COMPONENTS Widgets Quick DBus)
qt_standard_project_setup(REQUIRES 6.7)

qt_add_executable(peekbar src/main.cpp src/shell.h src/shell.cpp)
foreach(f Main Bar TaskButton Face)
    set_source_files_properties(src/${f}.qml PROPERTIES QT_RESOURCE_ALIAS ${f}.qml)
endforeach()
qt_add_qml_module(peekbar URI PeekBar QML_FILES src/Main.qml src/Bar.qml src/TaskButton.qml src/Face.qml NO_PLUGIN NO_IMPORT_SCAN)
target_include_directories(peekbar PRIVATE src)
target_compile_options(peekbar PRIVATE -Wall -Wextra)
target_compile_definitions(peekbar PRIVATE PEEKBAR_VERSION="${PROJECT_VERSION}")
target_link_libraries(peekbar PRIVATE Qt6::Widgets Qt6::Quick Qt6::DBus)

# KWin only shows the window list to a program whose .desktop file asks for it and has its full path in Exec.
set(PEEKBAR_EXEC ${CMAKE_INSTALL_FULL_BINDIR}/peekbar)
configure_file(data/peekbar.desktop.in peekbar.desktop @ONLY)

install(TARGETS peekbar)
install(FILES ${CMAKE_CURRENT_BINARY_DIR}/peekbar.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(FILES ${CMAKE_CURRENT_BINARY_DIR}/peekbar.desktop DESTINATION ${CMAKE_INSTALL_FULL_SYSCONFDIR}/xdg/autostart)
install(FILES docs/icon.svg DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps RENAME peekbar.svg)
