cmake_minimum_required(VERSION 3.20)
project(KanishkCheat LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(IMGUI third_party/imgui)
set(OUTPUT_EXE_NAME "KanishkCheat" CACHE STRING "Output executable base name")

add_executable(KanishkCheat WIN32
    src/main.cpp
    src/fx.cpp
    src/ui.cpp
    src/pages.cpp
    # Kernel bridge (BlueStacks VM / ADB attach, task+mm walk, libil2cpp lookup)
    src/kernel/gva_memory_bridge.cpp
    src/kernel/kernel_bridge.cpp
    src/kernel/kernel_structs.cpp
    src/kernel/maps_service.cpp
    src/kernel/memoryengine.cpp
    src/kernel/memory_platform.cpp
    src/kernel/wallhack.cpp
    # ESP data worker, combat worker & overlay
    src/esp/esp_data.cpp
    src/esp/esp_settings.cpp
    src/esp/namegun.cpp
    src/esp/silent_aim.cpp
    src/overlay.cpp
    ${IMGUI}/imgui.cpp
    ${IMGUI}/imgui_draw.cpp
    ${IMGUI}/imgui_tables.cpp
    ${IMGUI}/imgui_widgets.cpp
    ${IMGUI}/backends/imgui_impl_win32.cpp
    ${IMGUI}/backends/imgui_impl_dx11.cpp
)

target_include_directories(KanishkCheat PRIVATE src src/kernel src/esp ${IMGUI} ${IMGUI}/backends)
target_link_libraries(KanishkCheat PRIVATE d3d11 dxgi d3dcompiler dcomp dwmapi shlwapi winmm)
target_compile_definitions(KanishkCheat PRIVATE WIN32_LEAN_AND_MEAN UNICODE _UNICODE NOMINMAX _CRT_SECURE_NO_WARNINGS)
set_target_properties(KanishkCheat PROPERTIES OUTPUT_NAME "${OUTPUT_EXE_NAME}")

if(MSVC)
    target_compile_options(KanishkCheat PRIVATE /utf-8 /W3)
    target_link_options(KanishkCheat PRIVATE "/MANIFESTUAC:level='requireAdministrator' uiAccess='false'")
endif()

# Fonts are embedded in the binary via src/fonts_embedded.h.
