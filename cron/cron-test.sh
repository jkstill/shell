#!/usr/bin/env bash

: <<'END_COMMENT'

This is a dangerous script that will modify the crontab file and update the schedule for a specific script. Use with caution.

The purpose of this is to reschedule a particular cronjob to run two minutes from now.

This is useful for troubleshooting cronjobs that are not running as expected. You can use this script to reschedule the cronjob to run immediately and see if it runs successfully.

Be sure the target line you specify is unique.

The script runs in dry run mode by default. To actually update the crontab file, set DRYRUN=false.

   SEARCH_OBJ='script-name.sh' CRONFILE=crontab.txt DRYRUN=true ./cron-test.sh

A backup for the current crontab in memory will be made before the update is applied. 


END_COMMENT

# create a back up of the current crontab in memory
[[ -d crontab-backup ]] || mkdir -p crontab-backup

[[ -f crontab-backup/crontab-backup.txt ]] || {
	crontab -l > crontab-backup/crontab-backup.txt
	chmod 400 crontab-backup/crontab-backup.txt
}

CRONFILE=${CRONFILE:-'crontab-example.txt'}

SEARCH_OBJ=${SEARCH_OBJ:-'NA'}

[[ $SEARCH_OBJ == 'NA' ]] && {
	echo
	echo "Please set SEARCH_OBJ to the object to search for in the cron file"
	echo "SEARCH_OBJ='script-name.sh' CRONFILE=crontab.txt DRYRUN=true ./cron-test.sh"
	echo "SEARCH_OBJ='update-podman.sh' CRONFILE=crontab-example.txt DRYRUN=true ./cron-test.sh"
	echo
	exit 1
}

star='"*"'
template="/^[0-9*]+.*@TARGET@/ { \$1=new_minute; \$2=@STAR@; \$3=@STAR@; \$4=@STAR@; \$5=@STAR@; } 1"
awkLine="${template//@TARGET@/$SEARCH_OBJ}"
awkLine="${awkLine//@STAR@/$star}"
#echo "awkLine: $awkLine"

[[ -w $CRONFILE ]] || {
	echo
	echo $CRONFILE must be writable
	echo
	exit 1
}

DRYRUN=${DRYRUN:-true}

if [[ $DRYRUN == true ]]; then
	echo
	echo "=== Dry Run ==="
	cronCMD="cat  "
	cronCMD2="echo  "
else
	echo
	echo "=== Real Run ==="
	cronCMD="crontab "
	cronCMD2="crontab -l "
fi

[[ $DRYRUN==true ]] && cat <<EOF

 cronCMD: $cronCMD
cronCMD2: $cronCMD2

EOF

# update the file to be two minutes from now
# the identity of the line to modify is hardcoded in the command
NEW_MINUTE=$( date +%M  |   awk '{printf "%02d\n", ($1 + 2) % 60}' )
#| awk -i inplace -v new_minute=${NEW_MINUTE} '/^[0-9].*update-podman.sh/ { $1=new_minute } 1' $CRONFILE \

awk -i inplace -v new_minute=${NEW_MINUTE} "$awkLine" $CRONFILE \
	&& $cronCMD $CRONFILE \
	&& $cronCMD2

[[ $? -ne 0 ]] && {
	echo
	echo "Error updating $CRONFILE"
	echo
	exit 1
}

versionControlType='rcs'

# RCS taking precedence over git if in a git repo
[[ -f RCS/$CRONFILE,v ]] || [[ -f $CRONFILE,v ]] || {
	versionControlType='NA'
}

[[ "$versionControlType" == 'NA' ]] && $(git branch >/dev/null 2>&1 ) && {
	versionControlType='git'
}

[[ "$versionControlType" == 'NA' ]] && {
	# use the backup file
	versionControlType='backup'
}

echo "=== Diff From $versionControlType version of $CRONFILE ==="

case $versionControlType in
	rcs)
		rcsdiff $CRONFILE
		;;
	git) git diff HEAD^ $CRONFILE
		;;
	backup) diff -u crontab-backup/crontab-backup.txt $CRONFILE
		;;
esac

