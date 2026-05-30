#!/usr/bin/env bash

source chooseFromMenu.sh

# LINES is a variable set by Bash that contains the number of lines in the terminal.
# However it does not seem to work from within a script, so we can use the `tput` command to get the number of lines in the terminal.

# Subtract 2 to account for the prompt and other overhead
numRows=$(tput lines) && (( numRows -= 5 )) || {
	# If tput fails, default to 10 rows.
	echo "Failed to get terminal size, defaulting to 10 rows." >&2
	numRows=10
}

declare -a selections
i=0
while IFS= read -r line; do
	 [[ i++ -eq $numRows ]] && break
	 selections+=("$line")
done < options.txt

#printf "Available options:\n"
#for i in "${!selections[@]}"; do
	 #printf "%d) %s\n" "$((i + 1))" "${selections[i]}"
#done

chooseFromMenu "Please make a choice:" selectedChoice "${selections[@]}"
echo "Selected choice: $selectedChoice"

