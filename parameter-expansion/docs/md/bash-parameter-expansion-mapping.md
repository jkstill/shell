# Bash Parameter Expansion. Utility Mapping Table

`p="/var/log/nginx/access.log"`  
`v="a:b:c"`  

| Task | Parameter expansion | Common external form |
| --- | --- | --- |
| basename of path | `${p##*/}` | `basename -- "$p"` |
| dirname of path | `${p%/*}` | `dirname -- "$p"` |
| remove extension | `${p%.*}` | `sed 's/\.[^./]*$//'` |
| extension only | `${p##*.}` | `awk -F. '{print $NF}'` |
| first field by : | `${v%%:*}` | `cut -d: -f1` |
| rest after first : | `${v#*:}` | `cut -d: -f2-` |
| last field by : | `${v##*:}` | `awk -F: '{print $NF}'` |
| before last : | `${v%:*}` | `sed 's/:[^:]*$//'` |
| replace first match | `${v/a/b}` | `sed 's/a/b/'` |
| replace all matches | `${v//a/b}` | `sed 's/a/b/g'` |
| lowercase | `${v,,}` | `tr '[:upper:]' '[:lower:]'` |
| uppercase | `${v^^}` | `tr '[:lower:]' '[:upper:]'` |
| substring | `${v:pos:len}` | `awk 'substr($0,pos+1,len)'` |
| length | `${#v}` | `wc -c` |
