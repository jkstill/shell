# Bash Parameter Expansion Quick Reference

Focus. String and path munging without external processes

## Trim operators

| Form | Meaning |
| --- | --- |
| `${v#p}` | trim left, shortest |
| `${v##p}` | trim left, longest |
| `${v%p}` | trim right, shortest |
| `${v%%p}` | trim right, longest |

## Path basics

```bash
p="/a/b/c.txt"
base=${p##*/}    # c.txt
dir=${p%/*}      # /a/b
stem=${base%.*}  # c
ext=${base##*.}  # txt
parent=${dir##*/}# b
```

## Delimiter splits

```bash
v="a:b:c"
left=${v%%:*}    # a
right=${v#*:}    # b:c
last=${v##*:}    # c
prelast=${v%:*}  # a:b
```

## Substring

```bash
s="abcdef"
${s:2}     # cdef
${s:2:3}   # cde
${s: -2}   # ef
```

## Replace

```bash
v="a-b-c"
${v/-/_}      # a_b-c
${v//-/_}     # a_b_c
${v/#a/A}     # A-b-c
${v/%c/C}     # a-b-C
```

## Case (bash 4+)

```bash
v="MiXeD"
${v,,}  # mixed
${v^^}  # MIXED
${v,}   # miXeD
${v^}   # MiXeD
```

## Defaults and errors

```bash
: "${x:=default}"   # set if empty
: "${x:-default}"   # use only
: "${x:?need x}"    # error if empty
: "${x:+alt}"       # alt if set
```

## Length

```bash
len=${#v}
```

## Whitespace trim

```bash
v="${v#"${v%%[!$' \t\r\n']*}"}"
v="${v%"${v##*[!$' \t\r\n']}"}"
```

## What replaces what

| Expansion | External |
| --- | --- |
| `${p##*/}` | `basename` |
| `${p%/*}` | `dirname` |
| `${v%%:*}` | `cut -d: -f1` |
| `${v#*:}` | `cut -d: -f2-` |
| `${v//a/b}` | `sed s/a/b/g` |
| `${v,,}` | `tr A-Z a-z` |
