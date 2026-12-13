# AWESOME Lang

Welcome to the AWESOME lang documentation!

AWESOME is a new take on C++. It keeps everything that makes C++ fast and powerful, but wraps the parts that are tedious or easy to get wrong in simpler, more readable syntax. Your code is transpiled to standard C++, so you still get the speed and the libraries, with less boilerplate in the way.

This guide covers the basics. Start with variables and functions, then read the sections on printing and input once they're written.

## Variables

Variables are declared with the `let` keyword. After `let`, you write the optional `const` keyword (if the value shouldn't change), then the type, then the name, then the value.

```
let const int cats be 50;
```

There are three ways to write the value:

```
let const int cats {50};     // brace initialization
let const int cats be 50;    // "be" form, the recommended style
let const int cats = 50      // C++-style assignment
```

The last form works, but it's strongly discouraged. It's the only form that mixes AWESOME keywords with raw C++ syntax, and it's easy to forget the semicolon. Stick with `be` for consistency.

Variables without `const` can be changed later:

```
let int lives be 6;
lives = lives - 1;
```

## Functions

Functions are declared with the `fn` keyword, similar to Rust. After `fn`, write the return type, the name, the parameters, and then the body.

```
fn int add(int a, int b) {
    return a + b;
}
```

A function that returns nothing uses `void`:

```
fn void greet(string name) {
    // body goes here
}
```

## Program entry point

Every program needs a `main` function that returns `int`. Use `send` to return a value from it:

```
fn int main() {
    let int lives be 6;
    send 0;
}
```

## Printing and input

Printing and reading input go through the AWESOME standard header, `ioshit.hpp`, which is preferred over using `iostream` (`cin` and `cout`) directly.

### Output

*TODO: document the output functions once the header is finished.*

### Input

*TODO: document the input functions once the header is finished.*

## What AWESOME gives you

AWESOME is built around freedom. You get the full power of C++ with a syntax you can read at a glance:

- **Readable declarations.** `let const int cats be 50;` reads like a sentence, and the type and name are always in the same place.
- **Full access to C++.** Any C++ library, template, or feature you can write in standard C++ can also be used in AWESOME. Anything the transpiler doesn't recognize passes through unchanged.
- **Less boilerplate.** Headers, namespaces, and common setup are handled for you, so you can focus on the logic.
- **Familiar ideas.** `fn` and `let` will feel natural to anyone who has used Rust or other modern languages.
- **Clear errors.** The checker catches reserved words used as names before any code is generated, so mistakes are caught early.

The one real restriction is that the reserved words (`let`, `fn`, `send`, `be`, `use`, `grab`, `float`) can't be used as variable or function names. Everything else is yours to name.

AWESOME is still in progress, so expect the syntax and headers to grow over time.

## Editor support

Editor support for `.awe` files is available for VS Code, VSCodium, and Helix,
with clangd diagnostics and completions. See [the editor setup guide](editors/README.md)
for installation instructions.
