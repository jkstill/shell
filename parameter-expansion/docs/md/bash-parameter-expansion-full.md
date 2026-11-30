# Bash Parameter Expansion Cheat Sheet (Full Reference)

## Why this exists

Bash parameter expansion does string manipulation inside the shell. It avoids process creation overhead from utilities such as
`basename`, `dirname`, `cut`, `sed`, `awk`, and `tr`.
In tight loops, replacing external commands with expansions can reduce runtime dramatically.

## Rules of thumb

- Parameter expansion operates on variables, not streaming input.
- Patterns are shell globs, not regular expressions.
- Quote expansions unless you explicitly want word splitting or globbing.
- Use expansions for simple delimiter and suffix transforms. Use `awk`/`sed` for regex-heavy parsing.

## Core operators for trimming

### Prefix and suffix removal

| Form | Meaning | Match type |
| --- | --- | --- |
| `${v#pattern}` | remove from start | shortest |
| `${v##pattern}` | remove from start | longest |
| `${v%pattern}` | remove from end | shortest |
| `${v%%pattern}` | remove from end | longest |

### Mental model

- `#` trims from the left.
- `%` trims from the right.
- doubling means greedy.
- patterns are globs such as `*`, `?`, and `[abc]`.

### Examples

```bash
v="aa/bb/cc.txt"

${v#*/}    -> bb/cc.txt
${v##*/}   -> cc.txt
${v%/*}    -> aa/bb
${v%%/*}   -> aa
```

## Path munging cookbook

Assume:

```bash
p="/var/log/nginx/access.log"
```

### Basename and dirname

```bash
base=${p##*/}   # access.log
dir=${p%/*}     # /var/log/nginx
```

Utility equivalents:

```bash
base=$(basename -- "$p")
dir=$(dirname -- "$p")
```

### Extension and stem

```bash
stem=${base%.*}   # access
ext=${base##*.}   # log
```

For multi-extensions:

```bash
f="archive.tar.gz"
stem1=${f%.*}     # archive.tar
ext1=${f##*.}     # gz
stem2=${f%%.*}    # archive
```

### Parent directory name (last segment of dirname)

```bash
parent=${dir##*/}   # nginx
```

### Join, normalize, and guard

```bash
# join pieces safely
out="${dir}/${stem}.csv"

# ensure non-empty before use (fails fast)
: "${p:?path required}"

# default if empty
: "${dir:=.}"
```

### Strip a known prefix if present

```bash
x="/mnt/data/file.txt"
y=${x#/mnt/}     # data/file.txt
```

### Strip a known suffix if present

```bash
x="report.csv.bak"
y=${x%.bak}      # report.csv
```

### Remove everything up to the first slash

```bash
x="a/b/c"
y=${x#*/}        # b/c
```

### Remove everything after the last slash

```bash
x="a/b/c"
y=${x%/*}        # a/b
```

### Split around delimiters, cut-style

```bash
v="host01.domain.com"
short=${v%%.*}   # host01
rest=${v#*.}     # domain.com
```

## Substring extraction

### By position

```bash
s="abcdef"

${s:2}     -> cdef
${s:2:3}   -> cde
${s: -2}   -> ef   # note the space before -2
```

## Search and replace

| Form | Meaning |
| --- | --- |
| `${v/pat/repl}` | replace first match |
| `${v//pat/repl}` | replace all matches |
| `${v/#pat/repl}` | replace at start |
| `${v/%pat/repl}` | replace at end |

### Examples

```bash
v="a-b-c"
${v/-/_}     -> a_b-c
${v//-/_}    -> a_b_c

p="/a/b/c.txt"
${p//\//_}   -> _a_b_c.txt
```

### Compare to sed

```bash
sed 's/-/_/'     # first
sed 's/-/_/g'    # all
```

Use `sed` when you need regex capture groups or complex patterns.

## Case conversion (bash 4+)

```bash
v="MiXeD"
${v,,}   -> mixed
${v^^}   -> MIXED
${v,}    -> miXeD
${v^}    -> MiXeD
```

## Defaults, errors, conditionals

| Form | Meaning |
| --- | --- |
| `${v:-d}` | use d if unset or empty, do not assign |
| `${v:=d}` | assign d if unset or empty |
| `${v:?msg}` | error if unset or empty |
| `${v:+alt}` | use alt if set and non-empty |

## Length

```bash
len=${#v}
```

## Whitespace trimming (verbose, glob-based)

```bash
# leading
v="${v#"${v%%[!$' \t\r\n']*}"}"
# trailing
v="${v%"${v##*[!$' \t\r\n']}"}"
```

## When to use what

| Prefer parameter expansion | Prefer external tools |
| --- | --- |
| tight loops, thousands of iterations | complex regex parsing |
| simple delimiters, suffix/prefix logic | multi-field logic, arithmetic |
| path manipulation and renaming | streaming text pipelines |
