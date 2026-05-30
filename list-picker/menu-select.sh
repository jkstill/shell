#!/usr/bin/env bash


declare -a selections
i=0
while IFS= read -r line; do
	 #[[ i++ -eq $numRows ]] && break
	 selections+=("$line")
done < options.txt
selections+=("Quit")

echo "Please select an option:"
#echo "${selections[@]}"

select opt in "${selections[@]}"; do

	case $opt in
		"Q) Quit")
			echo "Exiting..."
			break
			;;
		*)
			echo "You selected: $opt"
			break
			;;
	esac

done
