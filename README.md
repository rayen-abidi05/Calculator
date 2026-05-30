# 🧮 Programmable Calculator — Flex & Bison

A feature-rich programmable calculator built with **Flex** (lexical analysis) and **Bison** (parsing), implemented in **C**. This project demonstrates core compiler construction concepts including tokenization, grammar rules, operator precedence, and symbol table management.

---

## ✨ Features

- **Arithmetic operators** — `+`, `-`, `*`, `/`, `^`, `%`
- **Correct precedence & associativity** — follows standard math rules
- **Right-associative power operator** — `2^3^2 = 2^(3^2) = 512`
- **Scientific functions** — `sin()`, `cos()`, `log()`, `exp()`, `sqrt()`, `abs()`
- **Symbol table** — store and reuse variables (e.g. `x = 10`)
- **Built-in constants** — `pi` and `e` predefined
- **`ans` variable** — automatically stores the last result
- **Compound assignment** — `x += 5`, `x -= 2`, `x *= 3`, `x /= 4`
- **Increment / Decrement** — `x++`, `x--`, `++x`, `--x`
- **Interactive REPL** — type expressions line by line
- **Error handling** — division by zero, undefined variables, syntax errors
- **`vars` command** — display all defined variables
- **`quit` / `exit`** — exit the calculator

---

## 📁 Project Structure

```
calculator/
├── lexer.l        # Lexical analyzer (Flex) — tokenizes input
├── parser.y       # Parser + main() (Bison) — grammar & evaluation
├── symtable.h     # Symbol table interface
├── symtable.c     # Symbol table implementation
└── Makefile       # Build automation
```

---

## 🔧 Build & Run

### Prerequisites

```bash
sudo apt update
sudo apt install flex bison gcc -y
```

### Compile

```bash
# Step 1 — Generate parser
bison -d parser.y

# Step 2 — Generate lexer
flex lexer.l

# Step 3 — Compile everything
gcc -Wall -g -o calculatrice parser.tab.c lex.yy.c symtable.c -lm
```

Or simply with the Makefile:

```bash
make
```

### Run

```bash
./calculatrice
```

---

## 💡 Usage Examples

### Basic Arithmetic
```
>> 2 + 3 * 4
  = 14
>> (2 + 3) * 4
  = 20
>> 10 / 3
  = 3.33333
```

### Power Operator (right-associative)
```
>> 2^10
  = 1024
>> 2^3^2
  = 512        ← evaluated as 2^(3^2), not (2^3)^2
```

### Variables
```
>> x = 10
  x = 10
>> x += 5
  x = 15
>> x++
  = 15         ← post-increment: returns old value, then increments
>> x
  = 16
```

### Scientific Functions
```
>> sin(0)
  = 0
>> cos(pi)
  = -1
>> sqrt(16)
  = 4
>> log(e)
  = 1
>> abs(-42)
  = 42
```

### `ans` Variable
```
>> 100 / 4
  = 25
>> ans + 5
  = 30
>> ans * 2
  = 60
```

### Built-in Constants
```
>> pi
  = 3.14159
>> e
  = 2.71828
>> 2 * pi * 5
  = 31.4159
```

### Commands
```
>> vars          # show all defined variables
>> quit          # exit the program
```

---

## 🧠 How It Works

### Architecture

```
User Input
    │
    ▼
┌─────────┐     tokens      ┌─────────┐     result
│  Flex   │ ─────────────▶  │  Bison  │ ──────────▶ Output
│ lexer.l │                 │parser.y │
└─────────┘                 └─────────┘
                                  │
                             ┌────▼────┐
                             │ Symbol  │
                             │  Table  │
                             └─────────┘
```

### Operator Precedence (low → high)

| Operator | Type | Associativity |
|---|---|---|
| `=` `+=` `-=` `*=` `/=` | Assignment | Right |
| `==` `!=` | Equality | Left |
| `<` `>` `<=` `>=` | Comparison | Left |
| `+` `-` | Additive | Left |
| `*` `/` `%` | Multiplicative | Left |
| `-` (unary) | Unary minus | Right |
| `^` | Power | **Right** |
| `++` `--` | Increment | Left |

### Why is `^` right-associative?
```
2^3^2  with %left  → (2^3)^2 = 64   ✗
2^3^2  with %right → 2^(3^2) = 512  ✓ (mathematical convention)
```

---

## 📚 Concepts Demonstrated

- **Lexical analysis** with Flex — pattern matching using regular expressions
- **Syntactic analysis** with Bison — LALR(1) bottom-up parsing
- **Shift/Reduce conflict resolution** via `%left` / `%right` declarations
- **Semantic actions** — embedding C code in grammar rules (`$$ = $1 + $3`)
- **Symbol table** — linear search over a static array
- **`%union`** — handling multiple value types (`double` and `char*`)
- **`%prec`** — resolving unary minus ambiguity
- **Error recovery** — continuing after syntax errors with `yyerrok`

---

## 🛠️ Technologies

| Tool | Role |
|---|---|
| **Flex 2.6+** | Lexical analyzer generator |
| **Bison 3.x** | Parser generator (LALR) |
| **GCC** | C compiler |
| **C standard library** | `math.h`, `stdlib.h`, `string.h` |

---

## 📖 References

- [GNU Bison Manual](https://www.gnu.org/software/bison/manual/)
- [Flex Manual](https://westes.github.io/flex/manual/)
- *Compilers: Principles, Techniques, and Tools* — Aho, Lam, Sethi, Ullman (Dragon Book)
