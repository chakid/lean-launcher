cmake_minimum_required(VERSION 3.21)
project(LeanLauncher VERSION 2.4.0 LANGUAGES CXX RC)

function(add_launcher target)
add_executable(${target} WIN32
    src/main.cpp
    src/launcher.h
    src/file_index.h
    src/search.h
    src/pinyin.h
    src/pinyin_data.inc
    src/settings.h
    src/appearance.h
    src/translations.inc
    src/updates.h
    src/sha256.h
    src/sha512.h
    src/ed25519.h
    src/minisign.h
    src/update_apply.h
    src/calculator.h
    src/obsidian_config.h
    src/daily_note.h
    src/note_index.h
    src/pins.h
    src/settings_layout.h
    src/system_commands.h
    src/typed_input.h
    src/settings_io.h
    src/converter.h
    src/timezones.h
    src/pomodoro.h
    src/preview.h
    src/snippets.h
    src/window_behavior.h
    src/window_switcher.h
    src/expander.h
    src/LeanLauncher.manifest
    src/LeanLauncher.rc
)

target_compile_features(${target} PRIVATE cxx_std_17)
target_compile_definitions(${target} PRIVATE UNICODE _UNICODE NOMINMAX WIN32_LEAN_AND_MEAN _WIN32_WINNT=0x0A00)
if(MSVC)
target_compile_options(${target} PRIVATE /W4 /permissive- /utf-8 /sdl)
else()
target_include_directories(${target} PRIVATE src)
target_sources(${target} PRIVATE src/manifest.rc)
target_compile_options(${target} PRIVATE -Wall -Wextra -Wno-missing-field-initializers)
target_compile_options(${target} PRIVATE $<$<CONFIG:Release>:-Oz> -ffunction-sections -fdata-sections)
target_link_options(${target} PRIVATE -municode -static)
target_link_options(${target} PRIVATE $<$<CONFIG:Release>:-Wl,--gc-sections> $<$<CONFIG:Release>:-Wl,--icf=all> $<$<CONFIG:Release>:-Wl,--strip-all>)
target_link_libraries(${target} PRIVATE uuid)
endif()
target_link_libraries(${target} PRIVATE
    dwmapi
    shell32
    shlwapi
    user32
    gdi32
    ole32
    d2d1
    dwrite
    windowscodecs
    imm32
    advapi32
    winhttp
    powrprof
    version
)

set_target_properties(${target} PROPERTIES
    VS_GLOBAL_EnableCppCoreCheck false
    INTERPROCEDURAL_OPTIMIZATION_RELEASE TRUE
)
# Match LeanLauncher.vcxproj's Release settings (WholeProgramOptimization +
# EnableCOMDATFolding/OptimizeReferences) so the CMake and MSBuild build
# paths produce the same size binary - CMake's own Release defaults don't
# enable whole-program optimization or linker dead-code/COMDAT folding.
if(MSVC)
target_link_options(${target} PRIVATE $<$<CONFIG:Release>:/OPT:REF> $<$<CONFIG:Release>:/OPT:ICF>)
endif()
endfunction()

add_launcher(LeanLauncher)

include(CTest)
if(BUILD_TESTING)
    add_executable(LeanLauncherCoreTests tests/core_tests.cpp)
    target_compile_features(LeanLauncherCoreTests PRIVATE cxx_std_17)
    if(MSVC)
        target_compile_options(LeanLauncherCoreTests PRIVATE /W4 /permissive- /utf-8)
    else()
        target_compile_definitions(LeanLauncherCoreTests PRIVATE _WIN32_WINNT=0x0A00)
        target_compile_options(LeanLauncherCoreTests PRIVATE -Wall -Wextra -Wno-missing-field-initializers)
        target_link_options(LeanLauncherCoreTests PRIVATE -static)
        target_link_libraries(LeanLauncherCoreTests PRIVATE uuid)
    endif()
    target_link_libraries(LeanLauncherCoreTests PRIVATE winhttp ole32 shell32 shlwapi)
    add_test(NAME LeanLauncherCoreTests COMMAND LeanLauncherCoreTests)

    # Separate class, mutex, fixture apps, and no global shortcut. Never attaches
    # to or replaces a user's running launcher.
    add_launcher(LeanLauncherUiTests)
    target_compile_definitions(LeanLauncherUiTests PRIVATE LEANLAUNCHER_UI_TEST)
endif()
