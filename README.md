# Tiny RegExp - NFA-Based Regular Expression Engine

A simple yet educational implementation of a regular expression engine using Non-deterministic Finite Automaton (NFA) in Ruby.

## Overview

This project implements a regular expression engine from scratch, demonstrating the theoretical foundations of pattern matching. The implementation follows the classic compiler pipeline: Lexical Analysis => Parsing => AST Construction => NFA Generation => Pattern Matching.

## Features

### Supported Operations

- **Character Matching**: Match literal characters
- **Concatenation**: Sequential character matching (`abc`)
- **Alternation**: Match one of several options (`a|b`)
- **Kleene Closure**: Zero or more repetitions (`a*`)
- **Grouping**: Use parentheses to control precedence (`(a|b)c`)

### Architecture

The engine consists of five main components:

1. **Lexer** (`regex_engine.rb:129-159`): Converts regex pattern strings into tokens
2. **Parser** (`regex_engine.rb:189-265`): Builds an Abstract Syntax Tree (AST) from tokens using recursive descent parsing
3. **AST** (`regex_engine.rb:161-185`): Represents the parsed regex structure
4. **ASTToNFA** (`regex_engine.rb:268-309`): Transforms AST into NFA structure
5. **Evaluator** (`regex_engine.rb:312-360`): Matches input text against the NFA using epsilon-closure algorithm

## Installation

No external dependencies required for basic usage. Just clone the repository:

```bash
git clone <repository-url>
cd tiny-regexp-rb
```

For development (type checking):

```bash
bundle install
```

## Running the Engine

### Interactive Ruby (IRB)

```bash
irb -r ./regex_engine.rb
```

Then you can create and test patterns interactively:

```ruby
regex = RegexEngine.new('(a|b)*c')
regex.match?('abc')  # => true
```

### Ruby Script

Create a Ruby script that requires the engine:

```ruby
require_relative 'regex_engine'

regex = RegexEngine.new('(a|ab)*c')
puts regex.match?('abc')  # => true
puts regex.match?('ac')   # => true
puts regex.match?('c')    # => true
```

Run with:

```bash
ruby your_script.rb
```

## Usage

### Basic Usage

```ruby
require_relative 'regex_engine'

# Create a regex engine with a pattern
regex = RegexEngine.new('(a|b)*c')

# Test strings against the pattern
regex.match?('abc')  # => true
regex.match?('ac')   # => true
regex.match?('c')    # => true
regex.match?('ab')   # => false
```

### Examples

```ruby
# Simple concatenation
RegexEngine.new('abc').match?('abc')      # => true
RegexEngine.new('abc').match?('ab')       # => false

# Alternation
RegexEngine.new('a|b').match?('a')        # => true
RegexEngine.new('a|b').match?('b')        # => true
RegexEngine.new('a|b').match?('ab')       # => false

# Repetition
RegexEngine.new('a*').match?('')          # => true
RegexEngine.new('a*').match?('aaa')       # => true

# Complex patterns
RegexEngine.new('(a|ab)*c').match?('abc') # => true
RegexEngine.new('a(b|c)').match?('ab')    # => true
```

## Testing

The project uses Minitest for testing. Run all tests with:

```bash
ruby test/regex_engine_test.rb
```

Tests cover:
- NFA construction for each operation
- Lexical analysis
- Parsing various patterns
- Pattern matching evaluation

## Type Checking

This project includes RBS type signatures for static type checking using [Steep](https://github.com/soutaro/steep).

### RBS Signatures

Type signatures are defined in `sig/regex_engine.rbs`. These signatures describe the types of all classes, methods, and instance variables in the regex engine.

### Running Type Check

Install dependencies first:

```bash
bundle install
```

Run Steep to check types:

```bash
bundle exec steep check
```

The type checker will verify that the implementation matches the RBS type signatures and catch potential type errors.

### Configuration

Type checking configuration is defined in `Steepfile`:

```ruby
target :app do
  check 'regex_engine.rb'
  signature 'sig'
end
```

## Implementation Details

### NFA Construction

Each regex operation is represented as an NFA fragment with a start and accept state:

- **Character**: `start --char--> accept`
- **Concatenation**: Connects two NFAs via epsilon transition
- **Alternation**: Creates new start/accept states with epsilon transitions to both branches
- **Kleene Closure**: Adds epsilon transitions for zero-match and repetition

### Pattern Matching Algorithm

The evaluator uses the subset construction algorithm:

1. Start with epsilon-closure of initial state
2. For each input character, compute the set of reachable states
3. Compute epsilon-closure of resulting states
4. Accept if any final state is in the current state set

### Grammar

The parser implements the following grammar using recursive descent:

```
or     = concat ('|' concat)*
concat = repeat+
repeat = atom '*'*
atom   = CHAR | '(' or ')'
```

## Limitations

This is an educational implementation with several limitations:

- Only supports basic operations (no `+`, `?`, `{n,m}`, character classes, etc.)
- No capture groups or backreferences
- No anchors (`^`, `$`)
- Full string matching only (no substring search)
- Not optimized for performance

## Learning Resources

This implementation is based on classic automata theory. Key concepts:

- [Recursive Descent Parsing](https://www.sigbus.info/compilerbook#%E5%86%8D%E5%B8%B0%E4%B8%8B%E9%99%8D%E6%A7%8B%E6%96%87%E8%A7%A3%E6%9E%90)
- Thompson's Construction (NFA from regex)
- Epsilon-closure algorithm
- Non-deterministic Finite Automaton (NFA)

## License

This project is provided as-is for educational purposes.

## Contributing

This is an educational project. Feel free to fork and experiment with additional features like:

- Character classes (`[a-z]`, `\d`, `\w`)
- Additional quantifiers (`+`, `?`, `{n,m}`)
- Escape sequences
- Optimization (NFA to DFA conversion)
- Substring matching
