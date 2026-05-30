
## menu.sh

Uses `chooseFromMenu.sh` to display a menu of options and execute the selected option.

It is limited to the number of rows in the terminal, so it is not suitable for large lists of options. For larger lists, use `menu-select.sh` instead.

### chooseFromMenu.sh

A function for an interactive menu.

Found on StackOverflow: https://askubuntu.com/questions/1705/how-can-i-create-a-select-menu-in-a-shell-script/563226#563226

## menu-alt.sh

Mentioned on the previous AskUbuntu question, but I have not found it. 

I tried it, and it works poorly. I do not feel like fixing it.

## menu-select.sh

A simple script that uses the `select` Bash built-in command to display a menu of options and execute the selected option.

## options.txt

Created with:

```bash
 for n in $(seq -f '%003.0f' 1 100)
do
echo "Option $n"
done > options.txt
```
