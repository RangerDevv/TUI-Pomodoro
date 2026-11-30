#!/usr/bin/env bash

if [[ ! -t 0 || ! -t 1 ]]; then
	printf 'Please run this application in a terminal.\n' >&2
	exit 1
fi

# TUI toolkit for rendering the terminal interface

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
toolkit_path="$script_dir/lib/prompts.bash"
if [[ ! -r $toolkit_path ]]; then
	printf 'Cannot read Bash TUI Toolkit: %s\n' "$toolkit_path" >&2
	exit 1
fi
source "$toolkit_path"

break_seconds=300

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

render_line() {
	local row=$1 text=$2 color=$3 padding
	(( row > rows )) && return
	text=${text:0:columns}
	padding=$(( (columns - ${#text}) / 2 ))
	_cursor_to "$row" 1
	printf '\033[2K%*s%s%s%s' "$padding" '' "$color" "$text" "$reset_color"
}

# render the countdown timer and status

render_countdown() {
	local label=$1 remaining=$2 duration=$3 paused=$4
	local label_row=$(( (rows - 8) / 2 ))
	local display filled empty bar status phase_color
	(( label_row < 1 )) && label_row=1
	phase_color=$work_color
	[[ $label == Break ]] && phase_color=$break_color

	printf -v display '%02d:%02d' "$((remaining / 60))" "$((remaining % 60))"
	filled=$(( (duration - remaining) * 20 / duration ))
	printf -v bar '%*s' "$filled" ''
	bar=${bar// /#}
	printf -v empty '%*s' "$((20 - filled))" ''
	bar="${bar}${empty// /-}"
	if (( paused )); then
		status='PAUSED'
	else
		status='IN PROGRESS'
	fi

	# clear the screen before rendering (use of the TUI toolkit)
	printf '\033[2J\033[H'

	render_line "$label_row" 'T U I - P O M O D O R O' "$dim_color"
	render_line "$((label_row + 1))" "-- $label --" "$phase_color"
	render_line "$((label_row + 2))" "$display" "$bold_color"
	render_line "$((label_row + 3))" "[$bar]" "$phase_color"
	render_line "$((label_row + 4))" "$status" "$dim_color"
	if (( paused )); then
		render_line "$((label_row + 6))" '[Space] Resume   [r] Reset' "$reset_color"
	else
		render_line "$((label_row + 6))" '[Space] Pause    [r] Reset' "$reset_color"
	fi
	if [[ $label == Work ]]; then
		render_line "$((label_row + 7))" '[b] Break   [q] Quit' "$dim_color"
	else
		render_line "$((label_row + 7))" '[w] Work   [q] Quit' "$dim_color"
	fi
}

# countdown timer loop for a given label and duration

countdown() {
	local label=$1 duration=$2
	local end_time=$((SECONDS + duration))
	local remaining=$duration key read_status break_status
	local paused=0

	printf '\033[2J\033[H' # clear the screen at the start of the countdown loop

	while :; do
		if (( ! paused )); then
			remaining=$((end_time - SECONDS))
		fi
		(( remaining < 0 )) && remaining=0
		render_countdown "$label" "$remaining" "$duration" "$paused"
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
		case $key in # handle key press actions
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
				remaining=$duration
				end_time=$((SECONDS + remaining))
				;;
			b|B)
				if [[ $label == Work ]]; then
					if (( ! paused )); then
						remaining=$((end_time - SECONDS))
						(( remaining < 0 )) && remaining=0
					fi
					if (( remaining > 0 )); then
						countdown 'Break' "$break_seconds"
						break_status=$?
						(( break_status == 1 )) && return 1
						end_time=$((SECONDS + remaining))
						printf '\033[2J\033[H'
					fi
				fi
				;;
			w|W)
				if [[ $label == Break ]]; then
					return 2
				fi
				;;
			q|Q) return 1 ;;
		esac
	done
}

columns=$(tput cols 2>/dev/null || printf '80')
rows=$(tput lines 2>/dev/null || printf '24')
session_minutes=30
reset_color='' bold_color='' dim_color='' work_color='' break_color=''
if [[ -t 1 && ${TERM:-dumb} != dumb && ! -v NO_COLOR ]]; then
	reset_color=$'\033[0m'
	bold_color=$'\033[1m'
	dim_color=$'\033[2m'
	work_color=$'\033[1;36m'
	break_color=$'\033[1;33m'
fi


# display the welcome screen with session and break information
show_welcome() {
	local welcome_row=$(( (rows - 13) / 2 ))
	local line
	(( welcome_row < 1 )) && welcome_row=1
	printf '\033[2J\033[H'

	if (( columns >= 80 && rows >= 16 )); then
		for line in "${title[@]}"; do
			render_line "$welcome_row" "$line" "$work_color"
			((welcome_row++))
		done
	else
		render_line "$welcome_row" 'TUI-POMODORO' "$work_color"
		((welcome_row++))
	fi

	render_line "$((welcome_row + 1))" 'A LITTLE TIME FOR WHAT MATTERS' "$dim_color"
	render_line "$((welcome_row + 3))" "WORK SESSION   $session_minutes MIN" "$bold_color"
	render_line "$((welcome_row + 4))" "BREAK          $((break_seconds / 60)) MIN" "$dim_color"
	render_line "$((welcome_row + 6))" '[ Enter ]  START TIMER' "$work_color"
	render_line "$((welcome_row + 8))" '[e] Edit session     [q] Quit' "$dim_color"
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
			while countdown 'Work' "$((session_minutes * 60))"; do
				countdown 'Break' "$break_seconds"
				break_status=$?
				if (( break_status == 2 )); then
					continue
				fi
				if (( break_status == 0 )); then
					printf '\033[2J\033[H'
					render_line "$((rows / 2 > 0 ? rows / 2 : 1))" 'BREAK COMPLETE' "$break_color"
				fi
				break
			done
			break
			;;
		e|E)
			edit_session_length || break
			show_welcome
			;;
		q|Q) break ;;
	esac
done
