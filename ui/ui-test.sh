#!/usr/bin/env bash

source $HOME/shell/ui/ui.sh

username=$(ui_input "Input" "Please enter your username:" root)

echo "Username: $username"
#read -p "Press enter to continue"

ui_info "Status" "Starting backup"

#ui_password "Password" "Please enter your password:" 
password=$(ui_password "Password" "Please enter your password:")
echo "Password: $password"

fileSelected=$(ui_file_select "Please select a file to restore:")
echo "Selected file: $fileSelected"

if ui_yesno "Confirm" "Continue with the restore?"; then
  ui_info "Status" "Restoring backup"
  # Add your restore commands here
else
  ui_info "Status" "Restore canceled" 
  exit 1
fi

ui_error "Error" "An error occurred during the restore process"

ui_text "Information" "The restore process completed successfully"




