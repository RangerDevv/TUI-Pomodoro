#!/usr/bin/env bash

if [[ ! -t 0 || ! -t 1 ]]; then
	printf 'Please run this application in a terminal.\n' >&2
	exit 1
fi

title=(
	'TTTTT U   U III        PPPP                           _                 '
	'  T   U   U  I         P   P  ___  _ __ ___   ___   __| | ___  _ __ ___ '
	'  T   U   U  I   ----- PPPP  / _ \| '\''_ ` _ \ / _ \ / _` |/ _ \| '\''__/ _ \'
	'  T   U   U  I         P    | (_) | | | | | | (_) | (_| | (_) | | | (_) |'
	'  T    UUU  III        P     \___/|_| |_| |_|\___/ \__,_|\___/|_|  \___/ '
)

cleanup() {
	printf '\033[?25h\033[0m\n'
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

columns=$(tput cols 2>/dev/null || printf '80')
rows=$(tput lines 2>/dev/null || printf '24')

printf '\033[2J\033[H\033[?25l'
for ((line = 0; line < (rows - 8) / 2; line++)); do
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

while IFS= read -rsn1 key; do
	case $key in
		''|q|Q) break ;;
	esac
done
