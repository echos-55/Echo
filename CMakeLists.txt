cmake_minimum_required(VERSION 3.20)
project(echo VERSION 1.2.5 LANGUAGES C CXX)

# Lua (compiled as C) reports errors with longjmp through Echo's C++ API functions. With /EHsc MSVC assumes that
# extern "C" functions never throw and skips the destructors of those frames, leaving locks held and memory leaked;
# /EHs keeps the unwind information so the longjmp destroys them like an exception would.
if(MSVC)
    string(REPLACE "/EHsc" "/EHs" CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS}")
endif()

# Dear ImGui, unmodified upstream v1.92.3, fetched at configure time into the dependency cache (build/_deps), not
# kept in the source tree. The tag is only a convenient name: the commit it resolves to is verified below.
include(FetchContent)
set(ECHO_IMGUI_COMMIT bf75bfec48fc00f532af8926130b70c0e26eb099)
FetchContent_Declare(imgui
    GIT_REPOSITORY https://github.com/ocornut/imgui.git
    GIT_TAG v1.92.3
    GIT_SHALLOW TRUE)
FetchContent_MakeAvailable(imgui)
find_package(Git REQUIRED)
execute_process(COMMAND ${GIT_EXECUTABLE} -C ${imgui_SOURCE_DIR} rev-parse HEAD
    OUTPUT_VARIABLE echo_imgui_head OUTPUT_STRIP_TRAILING_WHITESPACE RESULT_VARIABLE echo_imgui_head_result)
if(NOT echo_imgui_head_result EQUAL 0 OR NOT echo_imgui_head STREQUAL ECHO_IMGUI_COMMIT)
    message(FATAL_ERROR "ImGui checkout is ${echo_imgui_head}, expected ${ECHO_IMGUI_COMMIT} (v1.92.3)")
endif()
set(ECHO_IMGUI_DIR ${imgui_SOURCE_DIR})

if(NOT DEFINED ECHO_OUTPUT_NAME)
    set(ECHO_OUTPUT_NAME "echo")
endif()

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

if(MSVC)
    # Static CRT keeps the executable standalone.
    set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")
endif()

if(WIN32)
    add_definitions(-D_WIN32_WINNT=0x0A00)
    add_definitions(-DWIN32_LEAN_AND_MEAN)
    add_definitions(-DNOMINMAX)
    add_definitions(-D_CRT_SECURE_NO_WARNINGS)
endif()

set(echo_sources
    # app
    src/app/main.cpp
    src/app/runtime_session.cpp
    src/app/workers.cpp
    src/app/map_loader.cpp
    $<$<CONFIG:Debug>:src/app/diagnostic_reports.cpp>

    # config
    src/config/settings.cpp
    src/config/first_run.cpp
    src/config/config_file.cpp
    src/config/library.cpp

    # core
    src/assets/kv3.cpp
    src/assets/resource.cpp
    src/assets/vpk.cpp
    src/assets/workshop_maps.cpp
    src/game/input/bindings.cpp
	 src/config/hotkeys.cpp
    src/platform/windows/input.cpp
    src/foundation/math/interpolation.cpp
    src/foundation/math/random.cpp
    src/foundation/math/vector.cpp
    src/game/memory/addresses.cpp
    src/game/memory/bound_services.cpp
    src/game/memory/convars.cpp
    src/game/memory/compatibility.cpp
    src/game/memory/entities.cpp
    src/game/memory/modules.cpp
    src/platform/windows/process.cpp
    src/game/memory/schemas.cpp
    src/game/state/camera.cpp
    src/game/state/local.cpp
    src/game/state/pose.cpp
    src/game/state/world.cpp
    src/game/state/seed_players.cpp

    # simulation
    $<$<CONFIG:Debug>:src/simulation/seed_diagnostics.cpp>
    $<$<CONFIG:Debug>:src/simulation/shot_trace.cpp>
    $<$<CONFIG:Debug>:src/app/trace_session.cpp>
    src/simulation/shot_state.cpp
    src/simulation/ballistics.cpp
    src/simulation/seed_weapon.cpp
    src/simulation/blast.cpp
    src/simulation/blast_loader.cpp
    src/game/body/bounds.cpp
    src/simulation/collision.cpp
    src/simulation/grenade.cpp
    src/game/body/hitboxes.cpp
    src/simulation/map_collision.cpp
    src/simulation/nav_mesh.cpp
    src/simulation/penetration.cpp
    src/game/body/skeleton.cpp

    # features
    src/features/aimbot/aimbot.cpp
    src/features/aimbot/aimbot_seed.cpp
    src/features/aimbot/aimbot_target.cpp
    src/features/aimbot/aimbot_recoil.cpp
    src/features/aimbot/aimbot_trigger.cpp
    src/features/aimbot/aimbot_internal.cpp
    src/features/aimbot/command_ring.cpp
    src/features/aimbot/grenade_aim.cpp
    src/features/trigger/seed_trigger.cpp
    src/features/aimbot/seed_plan.cpp
    src/features/aimbot/seed_state.cpp
    src/features/visuals/bomb.cpp
    src/features/visuals/bullet_impacts.cpp
    src/features/visuals/crosshair.cpp
	 src/features/visuals/event_log.cpp
    src/features/visuals/grenade_prediction.cpp
	src/features/visuals/hitsound.cpp
    src/features/visuals/item.cpp
    src/features/visuals/player.cpp
    src/features/visuals/projectile.cpp
    src/features/visuals/radar.cpp
    src/features/visuals/sound.cpp
    src/features/misc/auto_accept.cpp
	 src/features/misc/auto_stop.cpp
    src/features/misc/bhop.cpp
    src/features/misc/nade_helper.cpp
    src/features/misc/walk_bot.cpp
    src/features/misc/walk_bot_path.cpp
    src/features/misc/walk_bot_drive.cpp
    src/features/misc/walk_bot_view.cpp
    src/features/misc/walk_bot_combat.cpp
    src/features/misc/walk_bot_extras.cpp
    src/features/misc/walk_bot_render.cpp
    src/features/misc/match_flow.cpp
    src/game/panorama/panorama.cpp

    # render
    src/features/chams/animation.cpp
    src/features/chams/material.cpp
    src/features/chams/mesh_cache.cpp
    src/features/chams/mesh_extract.cpp
    src/features/chams/preview.cpp
    src/features/chams/renderer.cpp
    src/features/chams/texture.cpp
    src/render/text/localization.cpp
    src/ui/menu/menu.cpp
    src/ui/menu/widgets.cpp
    src/ui/menu/layout.cpp
    src/ui/menu/popups.cpp
    src/ui/menu/visual_editor.cpp
    src/ui/menu/combat_page.cpp
    src/ui/menu/combat_widgets.cpp
    src/ui/menu/aimbot_page.cpp
    src/ui/menu/triggerbot_page.cpp
    src/ui/menu/visuals_page.cpp
    src/ui/menu/misc_page.cpp
    src/ui/menu/configs_page.cpp
    src/ui/menu/scripts_page.cpp
    src/ui/menu/library_widgets.cpp
    src/ui/menu/guide_page.cpp
    src/platform/windows/open_folder.cpp
    src/platform/windows/user_settings.cpp
    src/render/presentation.cpp
    src/ui/presentation.cpp
    src/ui/overlay/input.cpp
    src/ui/overlay/overlay.cpp
    src/ui/overlay/hud.cpp
    src/render/text/esp_text.cpp
    src/ui/overlay/window_band.cpp
    src/ui/overlay/window.cpp

    # system
    src/diagnostics/log.cpp
    src/diagnostics/performance.cpp

    # local Lua scripting (no network API is linked into the product)
    src/scripting/runtime.cpp
    src/scripting/sandbox.cpp
    src/scripting/native_files.cpp
    src/scripting/radar_asset.cpp

    # build support and vendored UI
    src/stdafx.cpp
    ${ECHO_IMGUI_DIR}/imgui.cpp
    ${ECHO_IMGUI_DIR}/imgui_draw.cpp
    ${ECHO_IMGUI_DIR}/imgui_tables.cpp
    ${ECHO_IMGUI_DIR}/imgui_widgets.cpp
    ${ECHO_IMGUI_DIR}/misc/freetype/imgui_freetype.cpp
    ${ECHO_IMGUI_DIR}/backends/imgui_impl_dx11.cpp
    ${ECHO_IMGUI_DIR}/backends/imgui_impl_win32.cpp
)

option(ECHO_SEED_LOG "Instrument the seed trigger in Debug builds" OFF)
option(ECHO_PERF_LOG "Write low-overhead aggregate performance telemetry" OFF)
option(ECHO_WINDOWED_SESSION "Long-running ordinary-token windowed diagnostic session" OFF)
option(ECHO_WINDOWED_PROFILE "Diagnostic 90-second ordinary-token windowed capture; never for distribution" OFF)
if(ECHO_WINDOWED_PROFILE AND ECHO_WINDOWED_SESSION)
    message(FATAL_ERROR "Choose one diagnostic mode: profile or session")
endif()
if(ECHO_WINDOWED_PROFILE AND NOT ECHO_PERF_LOG)
    message(FATAL_ERROR "Windowed diagnostics require ECHO_PERF_LOG=ON")
endif()


# The tracked configs/legit.cfg is the product default.  Embed it at configure time
# so a clean installation does not depend on the source tree being present.
file(READ "${CMAKE_CURRENT_SOURCE_DIR}/configs/legit.cfg" ECHO_DEFAULT_PROFILE_HEX HEX)
string(REGEX REPLACE "([0-9a-f][0-9a-f])" "0x\\1," ECHO_DEFAULT_PROFILE_BYTES
    "${ECHO_DEFAULT_PROFILE_HEX}")
configure_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/src/config/default_profile.hpp.in"
    "${CMAKE_CURRENT_BINARY_DIR}/generated/config/default_profile.hpp"
    @ONLY
)

# The web radar is the only Lua script allowed outside the sandbox: its digest (text with CRLF folded to LF) is
# compiled in, so an edited or different file runs restricted. Changing the script needs a new build.
set(ECHO_RADAR_SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/lua/scripts/Echo Web Radar.lua")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${ECHO_RADAR_SCRIPT}")
file(READ "${ECHO_RADAR_SCRIPT}" ECHO_RADAR_TEXT)
string(REPLACE "\r" "" ECHO_RADAR_TEXT "${ECHO_RADAR_TEXT}")
string(SHA256 ECHO_RADAR_SHA256 "${ECHO_RADAR_TEXT}")
configure_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/src/scripting/trusted_scripts.hpp.in"
    "${CMAKE_CURRENT_BINARY_DIR}/generated/scripting/trusted_scripts.hpp"
    @ONLY
)

# Diagnostic metadata is fixed at configure time, never taken from runtime text.
if(NOT DEFINED ECHO_BUILD_REVISION)
    execute_process(COMMAND git -C "${CMAKE_CURRENT_SOURCE_DIR}" rev-parse --verify HEAD
        OUTPUT_VARIABLE ECHO_BUILD_REVISION OUTPUT_STRIP_TRAILING_WHITESPACE ERROR_QUIET)
    if(NOT ECHO_BUILD_REVISION)
        set(ECHO_BUILD_REVISION "unknown")
    else()
        execute_process(COMMAND git -C "${CMAKE_CURRENT_SOURCE_DIR}" diff --quiet HEAD
            RESULT_VARIABLE echo_dirty ERROR_QUIET)
        if(NOT echo_dirty EQUAL 0)
            string(APPEND ECHO_BUILD_REVISION "-dirty")
        endif()
    endif()
endif()
string(LENGTH "${ECHO_BUILD_REVISION}" echo_revision_length)
if(NOT ECHO_BUILD_REVISION MATCHES "^[A-Za-z0-9._-]+$" OR echo_revision_length GREATER 80)
    message(FATAL_ERROR "Diagnostic build revision must be a bounded identifier")
endif()
configure_file(src/diagnostics/build_identity.hpp.in generated/diagnostics/build_identity.hpp @ONLY)
add_library(echo_diagnostics STATIC src/diagnostics/journal.cpp src/diagnostics/crash_record.cpp src/diagnostics/report.cpp src/diagnostics/log_directory.cpp)
target_include_directories(echo_diagnostics PUBLIC src PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/generated")
target_link_libraries(echo_diagnostics PUBLIC shell32 ole32 bcrypt)
target_compile_definitions(echo_diagnostics PRIVATE ECHO_JOURNAL_CONFIGURATION="$<CONFIG>")
if(MSVC)
    target_compile_options(echo_diagnostics PRIVATE /utf-8)
endif()

add_library(echo_storage STATIC src/platform/windows/data_paths.cpp src/platform/windows/data_migration.cpp src/platform/windows/storage.cpp)
target_include_directories(echo_storage PUBLIC src)
target_link_libraries(echo_storage PUBLIC shell32 ole32)
if(MSVC)
    target_compile_options(echo_storage PRIVATE /utf-8 /W4)
endif()

set_source_files_properties(src/features/chams/mesh_cache.cpp PROPERTIES SKIP_PRECOMPILE_HEADERS ON)

add_library(echo_mesh_file STATIC src/features/chams/mesh_file.cpp)
target_include_directories(echo_mesh_file PUBLIC src)
target_link_libraries(echo_mesh_file PUBLIC echo_storage)
if(MSVC)
    target_compile_options(echo_mesh_file PRIVATE /utf-8 /W4)
endif()

add_executable(${PROJECT_NAME} ${echo_sources})
target_link_libraries(${PROJECT_NAME} PRIVATE echo_diagnostics echo_storage echo_mesh_file)
# The product is an ordinary user process: no elevation request, no UIAccess, no token changes.
set(ECHO_MANIFEST_LEVEL "asInvoker")
set(ECHO_MANIFEST_UIACCESS "false")
set_target_properties(${PROJECT_NAME} PROPERTIES OUTPUT_NAME "${ECHO_OUTPUT_NAME}" PDB_NAME "${ECHO_OUTPUT_NAME}")

target_precompile_headers(${PROJECT_NAME} PRIVATE src/stdafx.hpp)

target_include_directories(${PROJECT_NAME} PRIVATE
	${CMAKE_CURRENT_BINARY_DIR}/generated
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${ECHO_IMGUI_DIR}
    ${ECHO_IMGUI_DIR}/backends
)

target_compile_definitions(${PROJECT_NAME} PRIVATE
    # Echo opens no links or documents, so ImGui's generic ShellExecuteW "open anything" handler is left out of
    # the executable. The only thing it opens is its own data/log/script folders, through
    # platform::windows::open_folder, which starts explorer.exe on an existing directory and nothing else.
    IMGUI_DISABLE_DEFAULT_SHELL_FUNCTIONS
    # Release builds do not expose ImGui's metrics/debug windows; this also keeps their upstream FAQ link and
    # diagnostic strings out of the executable.
    IMGUI_DISABLE_DEBUG_TOOLS
    # Use the already-linked FreeType rasterizer. Each ESP glyph stores smooth
    # fill coverage and its one-pixel outline mask in one atlas rectangle.
    IMGUI_ENABLE_FREETYPE
    # Steam display names can contain emoji and symbols outside the BMP.
    IMGUI_USE_WCHAR32
    # ImVec2/ImVec4 arithmetic operators (upstream's own opt-in macro, previously set by editing imconfig.h).
    IMGUI_DEFINE_MATH_OPERATORS
    $<$<CONFIG:Debug>:ECHO_ENABLE_CONSOLE=1>
    $<$<NOT:$<CONFIG:Debug>>:ECHO_ENABLE_CONSOLE=0>
    $<$<CONFIG:Debug>:ECHO_SHOT_TRACE_ENABLED=1>
    $<$<NOT:$<CONFIG:Debug>>:ECHO_SHOT_TRACE_ENABLED=0>
    $<$<AND:$<CONFIG:Debug>,$<BOOL:${ECHO_SEED_LOG}>>:ECHO_SEED_LOG=1>
    $<$<BOOL:${ECHO_PERF_LOG}>:ECHO_PERF_LOG=1>
    $<$<BOOL:${ECHO_WINDOWED_PROFILE}>:ECHO_WINDOWED_PROFILE=1>
    $<$<BOOL:${ECHO_WINDOWED_SESSION}>:ECHO_WINDOWED_SESSION=1>
)

if(WIN32)
    target_link_libraries(${PROJECT_NAME} PRIVATE d3d11 d3dcompiler windowscodecs ole32 dxgi dwmapi dcomp winmm xaudio2 ntdll comdlg32 advapi32 shell32)
endif()

if(MSVC)
    target_compile_options(${PROJECT_NAME} PRIVATE /utf-8)
    target_compile_options(${PROJECT_NAME} PRIVATE
        $<$<CONFIG:Debug>:/Od;/Zi;/MP>
        $<$<CONFIG:Release>:/O2;/GL;/MP;/arch:AVX>
    )
    target_link_options(${PROJECT_NAME} PRIVATE
        "/MANIFESTUAC:level='${ECHO_MANIFEST_LEVEL}' uiAccess='${ECHO_MANIFEST_UIACCESS}'"
        # Imported DLLs are looked up in System32 only (LOAD_LIBRARY_SEARCH_SYSTEM32), not next to the executable.
        /DEPENDENTLOADFLAG:0x800
        # Keep incremental linker state out of the final EXE/PDB directory.
        "/ILK:${CMAKE_CURRENT_BINARY_DIR}/echo-$<CONFIG>.ilk"
        $<$<CONFIG:Debug>:/DEBUG>
        $<$<CONFIG:Release>:/LTCG;/OPT:REF;/OPT:ICF;/DEBUG:FULL>
        $<$<CONFIG:Release>:/SUBSYSTEM:WINDOWS>
        $<$<CONFIG:Release>:/ENTRY:mainCRTStartup>
        $<$<CONFIG:Release>:/PDBALTPATH:echo.pdb>
    )
else()
    target_compile_options(${PROJECT_NAME} PRIVATE
        $<$<CONFIG:Debug>:-O0;-g>
        $<$<CONFIG:Release>:-O3;-march=native>
    )
endif()

# Keep the release drop clean. Named candidates (including profile and the
# locked-executable fallback) belong to their own build tree's staging directory.
if(ECHO_OUTPUT_NAME STREQUAL "echo")
    set(echo_output_dir "${CMAKE_SOURCE_DIR}/build/bin")
else()
    set(echo_output_dir "${CMAKE_BINARY_DIR}/out")
endif()

set_target_properties(${PROJECT_NAME} PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${echo_output_dir}"
    PDB_OUTPUT_DIRECTORY "${echo_output_dir}"
)
foreach(config DEBUG RELEASE RELWITHDEBINFO MINSIZEREL)
    set_target_properties(${PROJECT_NAME} PROPERTIES
        RUNTIME_OUTPUT_DIRECTORY_${config} "${echo_output_dir}"
        PDB_OUTPUT_DIRECTORY_${config} "${echo_output_dir}"
    )
endforeach()

include(FetchContent)

FetchContent_Declare(
    lua
    URL https://www.lua.org/ftp/lua-5.4.8.tar.gz
    URL_HASH SHA256=4f18ddae154e793e46eeab727c59ef1c0c0c2b744e7b94219710d76f530629ae
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)
FetchContent_MakeAvailable(lua)
file(GLOB lua_sources CONFIGURE_DEPENDS "${lua_SOURCE_DIR}/src/*.c")
list(FILTER lua_sources EXCLUDE REGEX "/(lua|luac|onelua)\\.c$")
add_library(echo_lua STATIC ${lua_sources})
target_include_directories(echo_lua PUBLIC ${lua_SOURCE_DIR}/src)
target_link_libraries(${PROJECT_NAME} PRIVATE echo_lua)

FetchContent_Declare(
    freetype
    GIT_REPOSITORY https://github.com/freetype/freetype.git
    GIT_TAG VER-2-13-2
    GIT_SHALLOW TRUE
)
FetchContent_MakeAvailable(freetype)
target_link_libraries(${PROJECT_NAME} PRIVATE freetype)

FetchContent_Declare(
    meshoptimizer
    GIT_REPOSITORY https://github.com/zeux/meshoptimizer.git
    GIT_TAG v1.2 # v0.21 only decodes vertex codec version 0; CS2 emits version 1
    GIT_SHALLOW TRUE
)
FetchContent_MakeAvailable(meshoptimizer)
target_link_libraries(${PROJECT_NAME} PRIVATE meshoptimizer)

FetchContent_Declare(
    lz4
    GIT_REPOSITORY https://github.com/lz4/lz4.git
    GIT_TAG v1.9.4
    GIT_SHALLOW TRUE
    SOURCE_SUBDIR build/cmake
)
set(LZ4_BUILD_CLI OFF CACHE BOOL "" FORCE)
set(LZ4_BUILD_LEGACY_LZ4C OFF CACHE BOOL "" FORCE)
FetchContent_MakeAvailable(lz4)
target_link_libraries(${PROJECT_NAME} PRIVATE lz4_static)
target_include_directories(${PROJECT_NAME} PRIVATE ${lz4_SOURCE_DIR}/lib)

FetchContent_Declare(
    zstd
    GIT_REPOSITORY https://github.com/facebook/zstd.git
    GIT_TAG v1.5.6
    GIT_SHALLOW TRUE
    SOURCE_SUBDIR build/cmake
)
set(ZSTD_BUILD_PROGRAMS OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_SHARED OFF CACHE BOOL "" FORCE)
set(ZSTD_BUILD_STATIC ON CACHE BOOL "" FORCE)
set(ZSTD_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(ZSTD_LEGACY_SUPPORT OFF CACHE BOOL "" FORCE)
FetchContent_MakeAvailable(zstd)
target_link_libraries(${PROJECT_NAME} PRIVATE libzstd_static)
target_include_directories(${PROJECT_NAME} PRIVATE ${zstd_SOURCE_DIR}/lib)

FetchContent_Declare(
    nlohmann_json
    URL https://github.com/nlohmann/json/releases/download/v3.12.0/json.tar.xz
    URL_HASH SHA256=42f6e95cad6ec532fd372391373363b62a14af6d771056dbfc86160e6dfff7aa
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)
FetchContent_MakeAvailable(nlohmann_json)
target_link_libraries(${PROJECT_NAME} PRIVATE nlohmann_json::nlohmann_json)
