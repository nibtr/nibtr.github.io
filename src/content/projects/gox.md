+++
title = "gox"
description = "A simple tree-walk interpreter in Go"
publishedDate = "2026-12-04T09:11:36+0700"
repo = "https://github.com/nibtr/gox"
# demo = ""
+++

gox is a simple tree-walk interpreter written in Go.

The project is inspired by the book *Crafting Interpreters* but
with my own implementation to learn Go and understand how programming
languages work internally.

This is a learning project and implementation details will evolve over time.

**Status**: Work in progress.

## Tree-walk interpreter

The interpreter executes code by first parsing source code into an AST
(Abstract Syntax Tree), then recursively evaluating each node. No bytecode,
no VM. It is slow, but simple enough to learn from.

## Features

- Dynamic typing
- Garbage collection (borrowed from Go's runtime)
- Types: booleans, numbers (`float64`), strings, `nil`
- Expressions: arithmetic, comparison, logical (`and`/`or`), ternary
- Variables with lexical scoping
- Control flow: `if`/`else`, `while`, `for`, `break`, `continue`
- First-class functions and closures
- Classes with methods and `this`
- A native `clock()` function
- Standard lib (planned)

## A quick tour

### Variables and expressions

```js
var name = "gox";
var version = 0.1;

print name + " is here";            // gox is here
print version * 10;                 // 1
print 1 + 2 * 3 < 10 == !false;     // true
print 5 > 3 ? "bigger" : "smaller"; // bigger
print nil or "fallback";            // fallback
```

`nil` and `false` are falsey, everything else is truthy. `and`/`or`
short-circuit and return the operand itself rather than a boolean.

### Control flow

```js
var x = 7;
if x > 10 {
  print "big";
} else if x > 5 {
  print "medium"; // medium
} else {
  print "small";
}

for var i = 0; i < 10; i = i + 1 {
  if i == 2 continue;
  if i == 5 break;
  print i; // 0 1 3 4
}
```

### Functions and closures

Functions are values. They can be returned, passed around, and they
capture the environment they were defined in:

```js
func makeCounter() {
  var count = 0;
  func increment() {
    count = count + 1;
    return count;
  }
  return increment;
}

var a = makeCounter();
var b = makeCounter();
print a(); // 1
print a(); // 2
print b(); // 1 (independent state)

func compose(f, g) {
  func composed(x) {
    return f(g(x));
  }
  return composed;
}

func double(x) { return x * 2; }
func square(x) { return x * x; }
print compose(square, double)(3); // 36
```

Recursion works as you'd expect. The classic Tower of Hanoi:

```js
func hanoi(n, from, to, aux) {
  if n == 1 {
    print from + " -> " + to;
    return;
  }
  hanoi(n - 1, from, aux, to);
  print from + " -> " + to;
  hanoi(n - 1, aux, to, from);
}

hanoi(3, "A", "C", "B");
// A -> C, A -> B, C -> B, A -> C, B -> A, B -> C, A -> C
```

### Classes

Classes hold methods. Fields are added freely on instances, and `this`
refers to the instance a method was accessed from:

```js
class Counter {
  increment() {
    this.count = this.count + 1;
    return this;
  }
  show() {
    print this.name;
    print this.count;
  }
}

var c = Counter();
c.name = "clicks";
c.count = 0;
c.increment().increment().increment();
c.show(); // clicks, 3
```

Methods are bound to their instance, so you can pull one off and call
it later:

```js
var show = c.show;
c.count = 10;
show(); // clicks, 10
```

## How it works

A gox program goes through four stages:

```
source -> lexer -> tokens -> parser -> AST -> resolver -> interpreter
```

- **Lexer** (`lexer/`): turns raw text into tokens (`var`, `IDENTIFIER`,
  `NUMBER`, `+`, ...).
- **Parser** (`parser/`): a recursive descent parser that follows the
  grammar in [GRAMMAR.md](https://github.com/nibtr/gox/blob/main/GRAMMAR.md)
  and builds the AST. Each precedence level is one function.
- **Resolver** (`resolver/`): a static pass that walks the AST once before
  running it, works out which scope every variable refers to, and catches
  semantic errors early.
- **Interpreter** (`runtime/`): walks the AST with the visitor pattern and
  evaluates each node against a chain of environments.

### Why a resolver?

Without it, closures can see variables declared *after* them. Take this:

```js
var a = "global";
{
  func showA() {
    print a;
  }

  showA();
  var a = "block";
  showA();
}
```

A naive interpreter that looks up `a` dynamically prints `global` and then
`block`, because the inner `var a` shows up in the enclosing environment
between the two calls. The resolver binds `a` inside `showA` to the global
at declaration time, so gox prints `global` twice, as lexical scoping
says it should.

The same pass also rejects code that is syntactically fine but meaningless:

```
return "nope";
[line 1] error at 'return': Can't return from top-level code.

{ var a = a; }
[line 1] error at 'a': Can't read local variable in its own initializer.

func f() { print this; }
[line 1] error at 'this': Cannot use 'this' outside of a class
```

### Error recovery

The parser doesn't stop at the first syntax error. When it hits one, it
skips ahead to the next statement boundary and keeps going, so one run
reports every independent mistake:

```js
var a = ;
var 123 = 5;
if (true print "missing paren";
```

```
[line 1] error at ';': expect expression.
[line 2] error at '123': expect variable name.
[line 3] error at 'print': expect ')' after expression.
```

Runtime errors are reported with the line where they happened:

```
print "a" - 1;
[line 1] error at '-': operands must be two numbers
```

## Run

You can build to binary first by `go build -o bin/gox`, or can just run
with `go run main.go`.

```sh
go run main.go # run the repl
>>> 1 * (2 + 3)
5
>>> "a" + "b"
ab

go run main.go <file.gox> # or run a file
```

The REPL tries to parse the line as a bare expression first and prints its
value, then falls back to parsing it as a full program.

More sample programs live in
[tests/](https://github.com/nibtr/gox/tree/main/tests).

## What's missing

- `print` is a statement, not a function (yet)
- No class initializers or inheritance
- No modulo operator, and `+` won't mix strings with numbers
- No standard library besides `clock()`

## License

See [LICENSE](https://github.com/nibtr/gox/blob/main/LICENSE) for more information.

## Note

The VM version of the interpreter will be written in Rust, I hope.
