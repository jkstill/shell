#!/usr/bin/env bash

trap 'echo "# $LINENO:$BASH_LINENO main() - $BASH_COMMAND";read' DEBUG

# set -T will cause the DEBUG trap to be inherited by shell functions, command substitutions, and subshells.
# however, when used, it causes and extra invocation of the DEBUG trap before the first command of a function, which is not the case when set -T is not used.
# so, manually set in functions as required

#set -T

f1 () {
	trap 'echo "# $LINENO:$BASH_LINENO f1() - $BASH_COMMAND";read' DEBUG
	date
	hostname
}

date '+%Y-%m-%d %H:%M:%S'
f1

trap DEBUG # clear trap on DEBUG signal

