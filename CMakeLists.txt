cmake_minimum_required(VERSION 3.10)
project(git-each
  LANGUAGES CXX
  VERSION 1.2.1
  DESCRIPTION "broadcast git commands"
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)


find_package(PkgConfig REQUIRED)

file(GLOB EXEC_SRC "src/*.cpp")
add_executable(git-each ${EXEC_SRC})
target_compile_definitions(git-each PRIVATE GIT_EACH_VERSION="${PROJECT_VERSION}")
add_compile_options(-Wall -Wextra -Wpedantic -Werror)
include_directories(src/)

include(CheckSymbolExists)
check_symbol_exists(sendfile "sys/sendfile.h" HAVE_SEND_FILE_LINUX)

if(HAVE_SEND_FILE_LINUX)
  add_definitions(-DHAVE_SEND_FILE_LINUX)
endif()

include(cmake/tests.cmake)

install(TARGETS git-each RUNTIME DESTINATION bin)
install(FILES docs/git-each.1 DESTINATION share/man/man1)
install(FILES docs/git-each-format.5 DESTINATION share/man/man5)
install(FILES completions/_git-each DESTINATION share/zsh/site-functions)
install(FILES completions/git-each.bash DESTINATION share/bash-completion/completions RENAME git-each)
