# Bash Path Munging with Parameter Expansion

## Core patterns

```bash
p="/a/b/c.txt"

base=${p##*/}     # c.txt
dir=${p%/*}       # /a/b
stem=${base%.*}   # c
ext=${base##*.}   # txt
```

## Common transforms

### Get the parent directory name

```bash
parent=${dir##*/}   # b
```

### Replace extension

```bash
new="${dir}/${stem}.csv"
```

### Strip a mount prefix

```bash
p="/mnt/data/project/file.sql"
rel=${p#/mnt/data/}  # project/file.sql
```

### Ensure trailing slash removal

```bash
d="/tmp/work/"
d=${d%/}             # /tmp/work
```

### Ensure leading slash removal

```bash
x="/etc/passwd"
x=${x#/}             # etc/passwd
```

### Get Nth directory segment (simple two-step examples)

```bash
p="/a/b/c/d.txt"
first=${p#/}         # a/b/c/d.txt
seg1=${first%%/*}    # a
rest=${first#*/}     # b/c/d.txt
seg2=${rest%%/*}     # b
```

If you need arbitrary N, use arrays or IFS+read.

## Mapping for basename and dirname

| Parameter expansion | External command |
| --- | --- |
| `base=${p##*/}` | `base=$(basename -- "$p")` |
| `dir=${p%/*}` | `dir=$(dirname -- "$p")` |
| `stem=${base%.*}` | `stem=$(basename -- "$p" ."$ext")` |

## Path-safe habits

- Quote expansions: `"$p"`.
- Prefer `--` with external utilities when you must use them.
- Fail fast for required variables: `: "${p:?need p}"`.
