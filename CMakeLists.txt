cmake_minimum_required(VERSION 3.18)
if(NOT CMAKE_HOST_SYSTEM_NAME STREQUAL "Darwin")
  message(FATAL_ERROR "mtop requires macOS and an Apple GPU with a Metal driver.")
endif()
set(CMAKE_OSX_DEPLOYMENT_TARGET "11.0" CACHE STRING "Oldest supported macOS")
project(mtop LANGUAGES C OBJC)

set(upstream "${CMAKE_CURRENT_SOURCE_DIR}/vendor/nvtop")
set(nvtop_VERSION_MAJOR 3)
set(nvtop_VERSION_MINOR 4)
set(nvtop_VERSION_PATCH 0)
configure_file("${upstream}/include/nvtop/version.h.in" include/nvtop/version.h @ONLY)
if(NOT SKBUILD_PROJECT_VERSION)
  set(SKBUILD_PROJECT_VERSION "dev")
endif()

set(sources
  nvtop.c interface.c interface_layout_selection.c interface_options.c
  interface_setup_win.c interface_ring_buffer.c extract_gpuinfo.c
  pcie_utilization.c time.c plot.c meter.c ini.c nvlink_nvidia_disabled.c
  get_process_info_mac.c get_process_info_mac_utils.c extract_processinfo_mac.c
  info_messages_mac.c extract_gpuinfo_apple.m extract_gpuinfo_apple_ioreport.c
  extract_gpuinfo_apple_pci.c extract_gpuinfo_apple_smc.c extract_gpuinfo_apple_utils.m
)
list(TRANSFORM sources PREPEND "${upstream}/src/")
add_executable(mtop ${sources} src/MTOPHIDThermometer.m)
target_compile_features(mtop PRIVATE c_std_11)
target_include_directories(mtop PRIVATE src "${upstream}/include" "${PROJECT_BINARY_DIR}/include")
target_compile_definitions(mtop PRIVATE MTOP_VERSION="${SKBUILD_PROJECT_VERSION}"
  NVTOP_HAVE_WIDE_CURSES=1 NCURSES_WIDECHAR=1 _XOPEN_SOURCE_EXTENDED=1
  NCURSES_ENABLE_STDBOOL_H=1 _DARWIN_C_SOURCE)
target_compile_options(mtop PRIVATE -Werror=unguarded-availability-new)
# The SDK's ncurses is shipped with macOS. Keep the wheel free of Homebrew paths.
target_link_libraries(mtop PRIVATE "-lncurses"
  "-framework Metal" "-framework AppKit" "-framework CoreFoundation"
  "-framework Foundation" "-framework QuartzCore" "-framework IOKit")

add_custom_command(TARGET mtop POST_BUILD
  COMMAND /usr/bin/codesign --force --sign - --timestamp=none "$<TARGET_FILE:mtop>" VERBATIM)

if(SKBUILD)
  install(TARGETS mtop RUNTIME DESTINATION "${SKBUILD_SCRIPTS_DIR}")
  install(PROGRAMS "$<TARGET_FILE:mtop>" DESTINATION "${SKBUILD_SCRIPTS_DIR}" RENAME mps-top)
  install(PROGRAMS "$<TARGET_FILE:mtop>" DESTINATION "${SKBUILD_SCRIPTS_DIR}" RENAME metal-top)
else()
  install(TARGETS mtop RUNTIME DESTINATION bin)
  install(CODE "execute_process(COMMAND \"${CMAKE_COMMAND}\" -E create_symlink mtop \"\$ENV{DESTDIR}\${CMAKE_INSTALL_PREFIX}/bin/mps-top\")")
  install(CODE "execute_process(COMMAND \"${CMAKE_COMMAND}\" -E create_symlink mtop \"\$ENV{DESTDIR}\${CMAKE_INSTALL_PREFIX}/bin/metal-top\")")
endif()

option(MTOP_BUILD_TESTS "Build nvtop's Apple backend tests (requires GoogleTest)" OFF)
if(MTOP_BUILD_TESTS)
  enable_language(OBJCXX)
  enable_testing()
  find_package(GTest CONFIG REQUIRED)
  add_executable(apple_tests "${upstream}/tests/appleTests.mm"
    "${upstream}/src/extract_gpuinfo_apple_utils.m" "${upstream}/src/get_process_info_mac_utils.c")
  set_target_properties(apple_tests PROPERTIES OBJCXX_STANDARD 17 OBJCXX_STANDARD_REQUIRED YES)
  target_include_directories(apple_tests PRIVATE "${upstream}/include" "${upstream}/src")
  target_link_libraries(apple_tests PRIVATE GTest::gtest_main "-framework Foundation")
  set_property(TARGET apple_tests PROPERTY BUILD_RPATH "$<TARGET_FILE_DIR:GTest::gtest_main>")
  add_test(NAME apple_backend COMMAND apple_tests)
endif()
