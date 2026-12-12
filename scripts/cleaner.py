import os
import re
import sys

def check_reserved(text):
    # Returns a list of error strings. An empty list means no problems.
    RESERVED = {"grab", "use", "send", "be", "fn", "let", "float"}

    # Keywords whose "(...)" header is followed by a statement body.
    CONTROL = {"if", "while", "for"}

    # Terminators that end a statement. Add new ones here when you add syntax.
    STATEMENT_END = {";", "{", "}"}

    # Split the file into tokens. Strings, chars, comments, and whitespace are skipped.
    TOKEN_RE = re.compile(r"""
          (?P<skip>"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|//[^\n]*|/\*[\s\S]*?\*/)
        | (?P<space>\s+)
        | (?P<word>[A-Za-z_]\w*)
        | (?P<other>.)
    """, re.VERBOSE)

    tokens = []  # each entry: (text, line number, is_a_word)
    line = 1
    for m in TOKEN_RE.finditer(text):
        kind, value = m.lastgroup, m.group()
        if kind not in ("skip", "space"):
            tokens.append((value, line, kind == "word"))
        line += value.count("\n")

    # Work out which tokens end a statement, so we know where a new one starts.
    first_on_line = {}
    last_index_on_line = {}
    for idx, (value, ln, _) in enumerate(tokens):
        first_on_line.setdefault(ln, value)
        last_index_on_line[ln] = idx

    ends = [False] * len(tokens)
    paren_stack = []  # one entry per open "(": True if it belongs to if/while/for
    for idx, (value, ln, _) in enumerate(tokens):
        if value == "(":
            prev = tokens[idx - 1][0] if idx > 0 else None
            paren_stack.append(prev in CONTROL)
        elif value == ")":
            is_control = paren_stack.pop() if paren_stack else False
            if is_control:
                ends[idx] = True  # the body of if/while/for can start right after this
        elif value in STATEMENT_END and not paren_stack:
            # ; { } end a statement, but not inside parentheses (e.g. for (int i = 0; ...))
            ends[idx] = True

        if value == "else":
            ends[idx] = True  # "else" can be followed by a body without braces

        # A grab line is a preprocessor directive, so its last token ends the statement.
        if first_on_line.get(ln) == "grab" and last_index_on_line[ln] == idx:
            ends[idx] = True

    errors = []
    for i, (value, line, is_word) in enumerate(tokens):
        if not is_word or value not in RESERVED:
            continue

        prev = tokens[i - 1][0] if i > 0 else None
        # A statement starts at the beginning of the file or right after a terminator.
        # A new line by itself doesn't count, so "int" then newline then "use" is caught.
        statement_start = i == 0 or ends[i - 1]

        if value == "float":
            # "float" is only a type, right after let, fn, or inside <...>, (...), or a comma list
            ok = prev in ("let", "fn", "<", "(", ",")
        elif value == "be":
            # "be" is only valid in a "let ..." statement.
            # Walk back to where this statement starts and check that it begins with "let".
            s = i
            while s > 0 and not ends[s - 1]:
                s -= 1
            ok = s < i and tokens[s][0] == "let"
        else:
            # grab, use, send, fn, let are only valid at the start of a statement
            ok = statement_start

        if not ok:
            errors.append(f"line {line}: '{value}' is a reserved word and can't be used as a name")

    return errors

def clean(filePath):
    name = filePath.replace("awe", "cc")
    with open(name, "w"):
        pass  # Creates/empties the output file in Python without needing touch

    with open(filePath, "r") as file:
        content = file.read()

    check = check_reserved(content)

    if check != []:
        print("You used a keyword in a spot you shouldn't have! Fuck you!")
        os.system(f"rm {name}")
        sys.exit()

    # Keep "..." strings untouched, only replace words outside quotes
    def sub_outside_quotes(word, replacement, text):

        tail = r'[ \t]*' if replacement == "" else ''
        
        pattern = rf'("[^"\\]*(?:\\.[^"\\]*)*"|\'[^\'\\]*(?:\\.[^\'\\]*)*\'|//[^\n]*|/\*[\s\S]*?\*/)|\b{re.escape(word)}\b{tail}'

        def swap(match):
            if match.group(1) is not None:
                return match.group(1)  # Leave "..." alone
            return replacement

        return re.sub(pattern, swap, text)

    # Replace 'let' keyword with blank space
    content = sub_outside_quotes("let", "", content)

    # Replace 'grabbingFrom' with '#include'
    content = sub_outside_quotes("grab", "#include", content)

    # Replace 'def' with blank space
    content = sub_outside_quotes("fn", "", content)

    # Map float to double
    content = sub_outside_quotes("float", "double", content)

    # Map be to =
    content = sub_outside_quotes("be", "=", content)

    # Namespace shorthand
    content = sub_outside_quotes("use", "using namespace", content)

    # Return map to send
    content = sub_outside_quotes("send", "return", content)

    with open(name, "w") as file:
        file.write(content)

    print("Variables cleaned\n")

amount = int(input("How many files to clean?: "))

# Clean
files = []
for i in range(amount):
    temp = input(f"file path for file number {i}: ")
    temp = temp.strip()

    if not temp.endswith(".awe"):
        print("no...")
        sys.exit()
    
    files.append(temp)


for i in files:
    # Clean the dirty thing
    clean(i)

print("Transpiled to CPP!")
