# Bash Parameter Expansion Cheat Sheet

## Why Parameter Expansion Matters

Bash parameter expansion performs string manipulation entirely inside the shell.
This avoids process creation overhead from utilities such as `basename`,
`dirname`, `cut`, `sed`, and `awk`.

In tight loops or scripts processing tens of thousands of strings, replacing
external commands with parameter expansion can reduce runtime from minutes to seconds.

## General Notes

- Operates on shell variables only.
- Patterns use shell globs, not regular expressions.
- Always quote expansions unless word splitting is desired.
- Best suited for simple delimiter- and suffix-based transforms.

## Prefix and Suffix Removal

### Syntax Summary

| Form | Meaning | Match Type |
| --- | --- | --- |
| `${v#pattern}` | Remove from start | Shortest |
| `${v##pattern}` | Remove from start | Longest |
| `${v%pattern}` | Remove from end | Shortest |
| `${v%%pattern}` | Remove from end | Longest |

### Examples

```bash
v="aa/bb/cc.txt"

${v#*/}      -> bb/cc.txt
${v##*/}     -> cc.txt
${v%/*}      -> aa/bb
${v%%/*}     -> aa
```

### Comparison

| Parameter Expansion | External Utility |
| --- | --- |
| `${p##*/}` | `basename p` |
| `${p%/*}` | `dirname p` |

## Basename, Dirname, Extensions

### Common Patterns

```bash
p="/var/log/nginx/access.log"

base=${p##*/}     # access.log
dir=${p%/*}       # /var/log/nginx
stem=${base%.*}   # access
ext=${base##*.}   # log
```

### Utility Comparison

```bash
basename -- "$p"
dirname  -- "$p"
```

Parameter expansion is dramatically faster when used repeatedly inside loops.

## Substring Extraction

### By Position

```bash
s="abcdef"

${s:2}     -> cdef
${s:2:3}   -> cde
${s: -2}   -> ef
```

### Comparison

```bash
awk '{print substr($0,3,3)}'
```

Prefer expansion when positions are fixed and data is already in variables.

## Search and Replace

### Syntax

| Form | Meaning |
| --- | --- |
| `${v/pat/repl}` | Replace first match |
| `${v//pat/repl}` | Replace all matches |
| `${v/#pat/repl}` | Replace at start |
| `${v/%pat/repl}` | Replace at end |

### Examples

```bash
v="a-b-c"

${v/-/_}     -> a_b-c
${v//-/_}    -> a_b_c
```

### Comparison

```bash
sed 's/-/_/'
sed 's/-/_/g'
```

Use `sed` if regular expressions or capture groups are required.

## Case Conversion

(Bash 4+)

```bash
v="MiXeD"

${v,,}   -> mixed
${v^^}   -> MIXED
${v,}    -> miXeD
${v^}    -> MiXeD
```

### Comparison

```bash
tr '[:upper:]' '[:lower:]'
```

## Defaults, Errors, and Conditionals

| Form | Meaning |
| --- | --- |
| `${v:-d}` | Use default if unset or empty |
| `${v:=d}` | Assign default if unset or empty |
| `${v:?msg}` | Error if unset or empty |
| `${v:+alt}` | Use alt if set |

## Length

```bash
len=${#v}
```

### Comparison

```bash
wc -c <<<"$v"
```

## Whitespace Trimming (Advanced)

Pure parameter expansion trimming is possible but verbose:

```bash
# leading
v="${v#"${v%%[!$' \t\r\n']*}"}"
# trailing
v="${v%"${v##*[!$' \t\r\n']}"}"
```

For readability, consider wrapping this in a function.

## When to Use What

| Use Parameter Expansion | Use External Tools |
| --- | --- |
| High iteration loops | Complex regex parsing |
| Simple delimiters | Multi-field arithmetic |
| Path manipulation | Streaming input |
| Suffix/prefix logic | Readability over speed |

## Mental Model Summary

- `#` removes from the left
- `%` removes from the right
- doubling (`##`, `%%`) means “greedy”
- replacements are glob-based, not regex-based
