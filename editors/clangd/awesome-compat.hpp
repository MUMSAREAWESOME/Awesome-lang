// AWESOME editor compatibility header.
//
// clangd force-includes this file for every .awe buffer (see the repository
// .clangd file and editors/install.sh). It mirrors the keyword replacements in
// scripts/cleaner.py, so AWESOME source gets diagnostics and completions in
// the editor. Keep the list below in sync with the `replace` table in
// scripts/cleaner.py.
//
// The standard headers are included before any macro is defined, so the
// macros only rewrite the user's code and not the library's own code.
#pragma once

#include <algorithm>
#include <cmath>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

// Declarations
#define let
#define fn
#define be =
#define use using namespace

// Control and types
#define send return
#define float double

// Output and input (std::cout / std::cin)
#define print std::cout
#define readIn std::cin

// Smart pointers
#define unique std::unique_ptr
#define shared std::shared_ptr
#define mkunique std::make_unique
#define mkshared std::make_shared

// `grab <header>` becomes `#include <header>` in the transpiler. clangd can't
// parse that line, so the macro below removes the word and leaves the rest of
// the line as an error in the editor. The include itself still works after
// transpiling. Use `use std;` (or write `std::`) for the standard names.
#define grab
