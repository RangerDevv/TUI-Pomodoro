#!/usr/bin/env bash

if [[ ! -t 0 || ! -t 1 ]]; then
	printf 'Please run this application in a terminal.\n' >&2
	exit 1
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$script_dir/lib/prompts.bash"

title=(
	'TTTTT U   U III        PPPP                           _                 '
	'  T   U   U  I         P   P  ___  _ __ ___   ___   __| | ___  _ __ ___ '
	'  T   U   U  I   ----- PPPP  / _ \| '\''_ ` _ \ / _ \ / _` |/ _ \| '\''__/ _ \'
	'  T   U   U  I         P    | (_) | | | | | | (_) | (_| | (_) | | | (_) |'
	'  T    UUU  III        P     \___/|_| |_| |_|\___/ \__,_|\___/|_|  \___/ '
)

cleanup() {
	_cursor_blink_on
	printf '\033[0m\n'
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

center_line() {
	local text=$1
	local padding=$(( (columns - ${#text}) / 2 ))
	(( padding < 0 )) && padding=0
	printf '%*s%s\n' "$padding" '' "$text"
}

countdown() {
	local label=$1
	local end_time=$((SECONDS + $2))
	local remaining=$2 display key read_status
	local paused=0
	local label_row=$(( (rows - 2) / 2 ))
	(( label_row < 1 )) && label_row=1

	printf '\033[2J\033[H'

	while :; do
		if (( ! paused )); then
			remaining=$((end_time - SECONDS))
		fi
		(( remaining < 0 )) && remaining=0
		printf -v display '%02d:%02d' "$((remaining / 60))" "$((remaining % 60))"
		_cursor_to "$label_row" 1
		printf '\033[2K'
		center_line "$label"
		_cursor_to "$((label_row + 1))" 1
		printf '\033[2K'
		center_line "$display"
		_cursor_to "$((label_row + 2))" 1
		printf '\033[2K'
		if (( paused )); then
			center_line '[Space: Resume]  [r: Reset]  [q: Quit]'
		else
			center_line '[Space: Stop]  [r: Reset]  [q: Quit]'
		fi
		if [[ $label == Work ]]; then
			_cursor_to "$((label_row + 3))" 1
			printf '\033[2K'
			center_line '[b: Take a break]'
		fi
		(( remaining == 0 )) && break

		if (( paused )); then
			IFS= read -rsn1 key
			read_status=$?
		else
			IFS= read -rsn1 -t 1 key
			read_status=$?
		fi
		if (( read_status == 1 )); then
			return 1
		fi
		if (( read_status != 0 )); then
			continue
		fi
		case $key in
			' ')
				if (( paused )); then
					end_time=$((SECONDS + remaining))
					paused=0
				else
					remaining=$((end_time - SECONDS))
					(( remaining < 0 )) && remaining=0
					paused=1
				fi
				;;
			r|R)
				remaining=$2
				end_time=$((SECONDS + remaining))
				;;
			b|B)
				if [[ $label == Work ]]; then
					if (( ! paused )); then
						remaining=$((end_time - SECONDS))
						(( remaining < 0 )) && remaining=0
					fi
					if (( remaining > 0 )); then
						countdown 'Break' 300 || return 1
						end_time=$((SECONDS + remaining))
						printf '\033[2J\033[H'
					fi
				fi
				;;
			q|Q) return 1 ;;
		esac
	done
}

columns=$(tput cols 2>/dev/null || printf '80')
rows=$(tput lines 2>/dev/null || printf '24')
session_minutes=30

show_welcome() {
	printf '\033[2J\033[H'
	for ((line = 0; line < (rows - 10) / 2; line++)); do
		printf '\n'
	done

	if (( columns >= 80 )); then
		for line in "${title[@]}"; do
			center_line "$line"
		done
	else
		center_line 'TUI-Pomodoro'
	fi

	printf '\n\n'
	center_line '[ Start Timer ]'
	center_line "Session: $session_minutes minutes  [e: Edit]"
}

edit_session_length() {
	local input
	while :; do
		printf '\nSession length in minutes (1-999, Enter to cancel): '
		_cursor_blink_on
		if ! IFS= read -r input; then
			_cursor_blink_off
			return 1
		fi
		_cursor_blink_off
		[[ -z $input ]] && return 0
		if [[ $input =~ ^[0-9]{1,3}$ ]] && (( 10#$input >= 1 )); then
			session_minutes=$((10#$input))
			return 0
		fi
		printf 'Enter a whole number from 1 to 999.\n'
	done
}

_cursor_blink_off
show_welcome

while IFS= read -rsn1 key; do
	case $key in
		'')
			if countdown 'Work' "$((session_minutes * 60))" && countdown 'Break' 300; then
				printf '\033[2J\033[H'
				center_line 'Break complete'
			fi
			break
			;;
		e|E)
			edit_session_length || break
			show_welcome
			;;
		q|Q) break ;;
	esac
done
