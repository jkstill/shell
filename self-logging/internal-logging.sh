#!/usr/bin/env bash

: << 'LOGGING'

Here is one method of always logging everything from a script

No need to do it one the command line

LOGGING


logDir='logs';

mkdir -p $logDir

logFile=$logDir/self-logging-$(date +%Y-%m-%d_%H-%M-%S).log

# Redirect stdout ( > ) into a named pipe ( >() ) running "tee"
# process substitution
# clear/recreate the logfile

# save old channels
exec 3>&1
exec 4>&2

> $logFile
exec 1> >(tee -ia $logFile)
exec 2> >(tee -ia $logFile >&2)

# now all STDOUT/STDERR will be logged.

# it would be unwise to call this script recursively.

# if you would like to see the commands
# set -v

ls -l /

date

# Restore and close the saved descriptors.
exec 1>&3 3>&-
exec 2>&4 4>&-

echo
echo logFile: $logFile
echo


