
# Selected user-interface backend:
#
#   zenity
#   kdialog
#   dialog
#   whiptail
#   terminal
#   none
#
UI_BACKEND=none

declare -Ar UI_EXIT_OK=(
    [zenity]=0
    [kdialog]=0
    [dialog]=0
    [whiptail]=0
    [terminal]=0
)

declare -Ar UI_EXIT_CANCEL=(
    [zenity]=1
    [kdialog]=1
    [dialog]=1
    [whiptail]=1
    [terminal]=1
)

ui_has_graphical_session()
{
    [[ -n ${DISPLAY:-} || -n ${WAYLAND_DISPLAY:-} ]]
}

ui_has_terminal()
{
    [[ -t 0 && -t 1 ]]
}

ui_detect()
{
    UI_BACKEND=none

    # Prefer graphical tools when running in a graphical session.
    if ui_has_graphical_session; then
        if command -v zenity >/dev/null 2>&1; then
            UI_BACKEND=zenity
            return 0
        fi

        if command -v kdialog >/dev/null 2>&1; then
            UI_BACKEND=kdialog
            return 0
        fi
    fi

    # Terminal dialog programs require a usable terminal.
    if ui_has_terminal; then
        if command -v dialog >/dev/null 2>&1; then
            UI_BACKEND=dialog
            return 0
        fi

        if command -v whiptail >/dev/null 2>&1; then
            UI_BACKEND=whiptail
            return 0
        fi

        UI_BACKEND=terminal
        return 0
    fi

    # A script may still write messages to stderr even without a terminal.
    UI_BACKEND=none
    return 1
}

ui_info()
{
    local title=${1:-Information}
    local text=${2:-}

    case $UI_BACKEND in
        zenity)
            zenity \
                --info \
                --title="$title" \
                --text="$text"
            ;;

        kdialog)
            kdialog \
                --title "$title" \
                --msgbox "$text"
            ;;

        dialog)
            dialog \
                --title "$title" \
                --msgbox "$text" \
                10 70
            ;;

        whiptail)
            whiptail \
                --title "$title" \
                --msgbox "$text" \
                10 70
            ;;

        terminal)
            printf '\n%s\n%s\n\n' "$title" "$text" >&2
            ;;

        none)
            printf '%s: %s\n' "$title" "$text" >&2
            ;;
    esac
}

ui_error()
{
    local title=${1:-Error}
    local text=${2:-}

    case $UI_BACKEND in
        zenity)
            zenity \
                --error \
                --title="$title" \
                --text="$text"
            ;;

        kdialog)
            kdialog \
                --title "$title" \
                --error "$text"
            ;;

        dialog)
            dialog \
                --title "$title" \
                --msgbox "$text" \
                10 70
            ;;

        whiptail)
            whiptail \
                --title "$title" \
                --msgbox "$text" \
                10 70
            ;;

        terminal | none)
            printf 'ERROR: %s: %s\n' "$title" "$text" >&2
            ;;
    esac
}

ui_yesno()
{
    local title=${1:-Question}
    local text=${2:-Continue?}
    local answer

    case $UI_BACKEND in
        zenity)
            zenity \
                --question \
                --title="$title" \
                --text="$text"
            ;;

        kdialog)
            kdialog \
                --title "$title" \
                --yesno "$text"
            ;;

        dialog)
            dialog \
                --title "$title" \
                --yesno "$text" \
                10 70
            ;;

        whiptail)
            whiptail \
                --title "$title" \
                --yesno "$text" \
                10 70
            ;;

        terminal)
            while true; do
                printf '%s [y/n]: ' "$text" >&2

                if ! IFS= read -r answer; then
                    return 1
                fi

                case $answer in
                    [Yy] | [Yy][Ee][Ss])
                        return 0
                        ;;

                    [Nn] | [Nn][Oo] | '')
                        return 1
                        ;;
                esac
            done
            ;;

        none)
            # In a noninteractive context, default to "no".
            return 1
            ;;
    esac
}

ui_input()
{
    local title=${1:-Input}
    local text=${2:-Enter a value}
    local default_value=${3:-}
    local result

    case $UI_BACKEND in
        zenity)
            zenity \
                --entry \
                --title="$title" \
                --text="$text" \
                --entry-text="$default_value"
            ;;

        kdialog)
            kdialog \
                --title "$title" \
                --inputbox "$text" "$default_value"
            ;;

        dialog)
            result=$(
                dialog \
                    --stdout \
                    --title "$title" \
                    --inputbox "$text" \
                    10 70 \
                    "$default_value"
            ) || return

            printf '%s\n' "$result"
            ;;

        whiptail)
            result=$(
                whiptail \
                    --title "$title" \
                    --inputbox "$text" \
                    10 70 \
                    "$default_value" \
                    3>&1 1>&2 2>&3
            ) || return

            printf '%s\n' "$result"
            ;;

        terminal)
            printf '%s' "$text" >&2

            if [[ -n $default_value ]]; then
                printf ' [%s]' "$default_value" >&2
            fi

            printf ': ' >&2

            IFS= read -r result || return 1

            if [[ -z $result ]]; then
                result=$default_value
            fi

            printf '%s\n' "$result"
            ;;

        none)
            return 1
            ;;
    esac
}

ui_password()
{
    local title=${1:-Password}
    local text=${2:-Enter password}
    local result

    case $UI_BACKEND in
        zenity)
            zenity \
                --password \
                --title="$title"
            ;;

        kdialog)
            kdialog \
                --title "$title" \
                --password "$text"
            ;;

        dialog)
            result=$(
                dialog \
                    --stdout \
                    --title "$title" \
                    --passwordbox "$text" \
                    10 70
            ) || return

            printf '%s\n' "$result"
            ;;

        whiptail)
            result=$(
                whiptail \
                    --title "$title" \
                    --passwordbox "$text" \
                    10 70 \
                    3>&1 1>&2 2>&3
            ) || return

            printf '%s\n' "$result"
            ;;

        terminal)
            printf '%s: ' "$text" >&2
            IFS= read -r -s result || return 1
            printf '\n' >&2
            printf '%s\n' "$result"
            ;;

        none)
            return 1
            ;;
    esac
}

ui_text()
{
    local title=${1:-Output}
    local text=${2:-}

    case $UI_BACKEND in
        zenity)
            printf '%s\n' "$text" |
                zenity \
                    --text-info \
                    --title="$title" \
                    --width=800 \
                    --height=500
            ;;

        kdialog)
            # kdialog's text viewer works best with a temporary file.
            local tempfile

            tempfile=$(mktemp) || return 1
            printf '%s\n' "$text" > "$tempfile"

            kdialog \
                --title "$title" \
                --textbox "$tempfile" \
                800 500

            local rc=$?
            rm -f "$tempfile"
            return "$rc"
            ;;

        dialog)
            printf '%s\n' "$text" |
                dialog \
                    --title "$title" \
                    --programbox \
                    24 100
            ;;

        whiptail)
            whiptail \
                --title "$title" \
                --scrolltext \
                --msgbox "$text" \
                24 100
            ;;

        terminal | none)
            printf '\n%s\n%s\n\n' "$title" "$text"
            ;;
    esac
}

ui_file_select()
{
    local title=${1:-Select a file}

    case $UI_BACKEND in
        zenity)
            zenity \
                --file-selection \
                --title="$title"
            ;;

        kdialog)
            kdialog \
                --title "$title" \
                --getopenfilename .
            ;;

        dialog)
            dialog \
                --stdout \
                --title "$title" \
                --fselect "${PWD}/" \
                20 90
            ;;

        whiptail | terminal | none)
            ui_input "$title" "Enter the pathname"
            ;;
    esac
}

ui_detect

