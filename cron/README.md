Crontab Testing
================


When testing scripts in crontab, it is necessary to use a time that is two minutes ahead of the current time to get the script to run as soon as possible.

The following command can be used to update the minute field in crontab.txt to be two minutes ahead of the current time:

given a crontab line:
```
22 * * * * /usr/bin/sudo /home/jkstill/bin/update-podman.sh
```

Update the minute field to be two minutes ahead of the current time using the following command:

- date +%M 
  - the the minute now
- awk '{printf "%02d\n", ($1 + 2) % 60}' 
  - the minute two minutes from now, formatted as two digits
- update-podman.sh is the script that is being run in crontab
 - update in place the minute field in crontab.txt with the new minute value
 - alternatively process substitution in place using sed or awk rather than editing the file

The following command will update the minute field in crontab.txt to be two minutes ahead of the current time and then install the updated crontab:

```bash
date +%M | awk -i inplace -v new_minute=$( awk '{printf "%02d\n", ($1 + 2) % 60}' ) '/^[0-9].*update-podman.sh/ { $1=new_minute } 1' crontab.txt && crontab crontab.txt && crontab -l
```

Try modifying the example file:

```text
$  cat crontab-example.txt

# crontab entry format
#
# field          allowed values
# -----          --------------
# minute         0-59
# hour           0-23
# day of month   0-31
# month          0-12 (or names, see below)
# day of week    0-7 (0 or 7 is Sun, or use names)
# *     *   *   *    *  command to be executed
# -     -    -    -    -
# |     |     |     |     |
# |     |     |     |     +----- day of week (0 - 6) (Sunday=0)
# |     |     |     +------- month (1 - 12)
# |     |     +--------- day of month (1 - 31)
# |     +----------- hour (0 - 23)
# +------------- min (0 - 59)
#

# run system updates every Sunday
# also rebuilds the gemini cli-running image for AIHC

22 * * * * /usr/bin/sudo $HOME/bin/update-podman.sh

(py312-base) jkstill@poirot ~/shell/cron $
$  date +%M | awk -i inplace -v new_minute=$( awk '{printf "%02d\n", ($1 + 2) % 60}' ) '/^[0-9].*update-podman.sh/ { $1=new_minute } 1'  crontab-example.txt
(py312-base) jkstill@poirot ~/shell/cron $
$  cat crontab-example.txt

# crontab entry format
#
# field          allowed values
# -----          --------------
# minute         0-59
# hour           0-23
# day of month   0-31
# month          0-12 (or names, see below)
# day of week    0-7 (0 or 7 is Sun, or use names)
# *     *   *   *    *  command to be executed
# -     -    -    -    -
# |     |     |     |     |
# |     |     |     |     +----- day of week (0 - 6) (Sunday=0)
# |     |     |     +------- month (1 - 12)
# |     |     +--------- day of month (1 - 31)
# |     +----------- hour (0 - 23)
# +------------- min (0 - 59)
#

# run system updates every Sunday
# also rebuilds the gemini cli-running image for AIHC

57 * * * * /usr/bin/sudo $HOME/bin/update-podman.sh
```

## cron-tesh.sh

Use this script to schedule a targeted script to run in crontab two minutes from now. The script will update the minute field in crontab.txt to be two minutes ahead of the current time and then install the updated crontab.

Be careful with this script, it can be dangerous.

A backup of the current crontab in memory is made before anything else is done.

The default mode is DRYRUN=true, so you can check the changes you expect are actually the changes made.

```bash
$ ./cron-test.sh
Please set SEARCH_OBJ to the object to search for in the cron file
SEARCH_OBJ='script-name.sh' CRONFILE=crontab.txt DRYRUN=true ./cron-test.sh
SEARCH_OBJ='update-podman.sh' CRONFILE=crontab-example.txt DRYRUN=true ./cron-test.sh
```

```bash
$  SEARCH_OBJ='update-podman.sh' CRONFILE=crontab-example.txt DRYRUN=true ./cron-test.sh

=== Dry Run ===

 cronCMD: cat
cronCMD2: echo


# crontab entry format
#
# field          allowed values
# -----          --------------
# minute         0-59
# hour           0-23
# day of month   0-31
# month          0-12 (or names, see below)
# day of week    0-7 (0 or 7 is Sun, or use names)
# *     *   *   *    *  command to be executed
# -     -    -    -    -
# |     |     |     |     |
# |     |     |     |     +----- day of week (0 - 6) (Sunday=0)
# |     |     |     +------- month (1 - 12)
# |     |     +--------- day of month (1 - 31)
# |     +----------- hour (0 - 23)
# +------------- min (0 - 59)
#

# run system updates every Sunday
# also rebuilds the gemini cli-running image for AIHC

03 * * * * /usr/bin/sudo $HOME/bin/update-podman.sh


=== Diff From rcs version of crontab-example.txt ===
===================================================================
RCS file: RCS/crontab-example.txt,v
retrieving revision 1.1
diff -r1.1 crontab-example.txt
24c24
< 28 * * * * /usr/bin/sudo $HOME/bin/update-podman.sh
---
> 03 * * * * /usr/bin/sudo $HOME/bin/update-podman.sh
```






