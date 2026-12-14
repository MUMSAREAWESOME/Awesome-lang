# AWESOME

AWESOME is a thin syntax layer over C++. You write `.awe` files with a few
shorter keywords, and `scripts/cleaner.py` turns them into ordinary `.cc` files
that any C++ compiler can build. Anything AWESOME doesn't rewrite is passed
through unchanged, so C++ libraries, templates, and features still work.

This page covers the language, how to build a program, and where to find editor
support. The editor setup is in [editors/README.md](editors/README.md).

## Quick start

1. Write a program in a file ending in `.awe`:

   ```
   grab <iostream>
   use std;

   fn int main() {
       let int lives be 6;
       print << "Lives: " << lives << '\n';
       send 0;
   }
   ```

2. Transpile it. Run the cleaner from the repository root:

   ```
   python3 scripts/cleaner.py
   ```

   The script asks how many files to clean, then the path of each file. Paths
   are relative to where you run the script, and each must end in `.awe`:

   ```
   How many files to clean?: 1
   file path for file number 1: hello.awe
   ```

   The output is written next to the input as `hello.cc`.

3. Compile the result with a C++20 (or newer) compiler:

   ```
   g++ -std=c++20 hello.cc -o hello
   ./hello
   ```

## Variables

Declare a variable with `let`, then the type, then the name, then the value.
Three forms of the value are accepted:

```
let const int cats be 50;     // be-form, the recommended style
let int lives {6};            // brace initialization
let int score = 0;            // C++ assignment, passed through unchanged
```

`be` is only valid inside a `let` declaration. Leave out `const` for a value
that can change:

```
let int lives be 6;
lives = lives - 1;
```

## Functions

Declare a function with `fn`, then the return type, the name, the parameters,
and the body:

```
fn int add(int a, int b) {
    send a + b;
}

fn void greet(string name) {
    print << "Hi " << name << '\n';
}
```

`string` and `vector` are rewritten to `std::string` and `std::vector`, so
you don't need `use std;` for them. `send` returns a value.

Every program needs a `main` that returns `int`:

```
fn int main() {
    send 0;
}
```

## Control flow

`if`, `else`, `while`, and `for` are written as in C++:

```
if (lives > 3) {
    print << "healthy\n";
} else {
    print << "careful\n";
}

for (int i = 0; i < 3; i++) {
    print << i << '\n';
}
```

## Output and input

`print` and `readIn` are AWESOME keywords. They become `std::cout` and
`std::cin`, so the program needs `grab <iostream>`:

```
print << "Enter a number: ";
readIn >> n;
print << "You typed " << n << '\n';
```

Use `print << ...` and `readIn >> ...` as statements. They can't appear inside
other expressions.

### Helper header (optional)

`standardHeaders/ioshit.hpp` adds functions for reading values. Include it with
a path relative to the generated `.cc` file:

```
grab "standardHeaders/ioshit.hpp"

fn int main() {
    let int n be readInt();
    let int total be 0;
    for (int i = 0; i < n; i++) {
        let int value be readInt();
        total = total + value;
    }
    print << total << '\n';
    send 0;
}
```

| Function | Returns |
| --- | --- |
| `readInt()` | one `int` |
| `readFloat()` | one `double` (placeholder, returns 1.1) |
| `readString()` | the rest of the current line |
| `multiIntRead(n)` | a `std::vector<int>` with `n` values |
| `multiFloatRead(n)` | a `std::vector<double>` (placeholder, fixed values) |

The header uses `<print>`, so it needs a C++23 compiler such as GCC 14 or newer. Because `readString()` reads the rest of the
line, call it after the number reads have consumed their line, or it will return
an empty string.

## Keyword replacements

These are the rewrites `scripts/cleaner.py` makes. Words inside `"..."` strings
and comments are never changed.

| AWESOME | C++ output |
| --- | --- |
| `grab <header>` | `#include <header>` |
| `use` | `using namespace` |
| `send` | `return` |
| `be` | `=` |
| `fn` | (removed) |
| `let` | (removed) |
| `float` | `double` |
| `print` | `std::cout` |
| `readIn` | `std::cin` |
| `shared`, `mkshared` | `std::shared_ptr`, `std::make_shared` |
| `unique`, `mkunique` | `std::unique_ptr`, `std::make_unique` |
| `string` | `std::string` |
| `vector` | `std::vector` |

Smart pointers: the checker rejects the `unique`, `shared`, `mkunique`, and
`mkshared` shorthands in declarations. Write the full `std::` names instead:

```
grab <iostream>
grab <memory>
use std;

fn int main() {
    let std::unique_ptr<int> p be std::make_unique<int>(5);
    print << *p << '\n';
    send 0;
}
```

## Reserved words

These words can't be used as variable, function, or type names:

`grab`, `use`, `send`, `be`, `fn`, `let`, `float`, `unique`, `mkunique`,
`shared`, `mkshared`, `print`, `readIn`

The transpiler also restricts where some of them can appear:

- `grab`, `use`, `send`, `fn`, and `let` must start a statement.
- `print`, `readIn`, and the smart-pointer shorthands must start a statement.
- `be` may only appear in a `let` declaration.
- `float` may only follow `let`, `fn`, `<`, `(`, or `,`.

If the checker finds a misused word, it prints an error, deletes the output
file, and exits. The message doesn't say which line caused it, so search the
file for the reserved words above.

## Full example

This program uses most of the features above and transpiles and runs as shown:

```
grab <iostream>
use std;

fn int add(int a, int b) {
    send a + b;
}

fn void greet(string name) {
    print << "Hi " << name << '\n';
}

fn int main() {
    let const int cats be 50;
    let int lives {6};
    let int total be add(2, 3);
    let float ratio be 2.5;
    if (lives > 3) {
        print << "many\n";
    } else {
        print << "few\n";
    }
    for (int i = 0; i < 2; i++) {
        print << i << '\n';
    }
    greet("Bob");
    print << total << ' ' << ratio << ' ' << cats << '\n';
    send 0;
}
```

Output:

```
many
0
1
Hi Bob
5 2.5 50
```

## Files in this repository

- `scripts/cleaner.py`: the transpiler.
- `standardHeaders/ioshit.hpp`: optional input helpers.
- `editors/`: editor support and the installer (see [editors/README.md](editors/README.md)).
- `examples/`: sample programs (currently empty).
- `keywordList.txt`: notes on the keyword set.

## Limitations

- The transpiler is interactive. It asks for paths on standard input, so it
  doesn't take filenames as arguments yet.
- Error messages from the reserved-word check don't say which line failed.
- Output files are named by replacing `awe` with `cc` anywhere in the path. A
  directory name containing `awe` (for example `awesome/`) will break the output
  path.
