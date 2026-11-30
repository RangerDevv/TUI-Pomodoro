# TUI-Pomodoro

A simple Bash terminal timer for focused work sessions and breaks.

## The Problem

It can be difficult to keep track of focused work and regular breaks without interrupting your workflow. TUI-Pomodoro aims to provide a small, keyboard-driven timer that runs directly in a terminal.

## How It Works

The welcome screen starts a 30-minute work session by default, or lets you choose a duration from 1 to 999 minutes. The terminal displays the remaining time and progress while the Bash countdown loop handles keyboard input. When work ends, a five-minute break starts automatically and the program exits after it completes.

During work, you can also start a five-minute break with `b`; afterward, the work timer returns to its remaining time. Press `w` during a break to return to work early. For an on-demand break, work resumes with its previous remaining time and pause state; for an automatic break after completed work, a new work session starts. Space pauses or resumes the current timer, `r` resets the current phase, and `q` exits. Resetting preserves the running or paused state.

![System diagram showing the welcome screen, work timer, optional and automatic breaks, and terminal rendering](docs/system-diagram.svg)

The diagram source is [docs/system-diagram.dot](docs/system-diagram.dot).

## Tech Stack

- **Language:** Bash 4.2.
- **Library:** [Bash TUI Toolkit](https://github.com/timo-reymann/bash-tui-toolkit) 1.10.3 prompt module, bundled in [lib/prompts.bash](lib/prompts.bash) for cursor positioning and visibility.
- **External tools:** Git to clone the repository, a terminal.

## Setup And Run

1. Install Git, Bash, and open terminal.

2. Clone the repository and enter its directory:

	```sh
	git clone https://github.com/RangerDevv/TUI-Pomodoro.git
	cd TUI-Pomodoro
	```

3. Run the application in an interactive terminal:

	```sh
	bash main.sh
	```

## Roadmap

- [x] Create a terminal welcome screen.
- [x] Add work and automatic break countdowns.
- [x] Add pause, resume, reset, and quit controls.
- [x] Allow on-demand breaks that preserve remaining work time.
- [x] Allow users to configure the work-session length.
- [x] Add a progress display and terminal UI styling.
- [ ] Add notifications and sound effects.
- [ ] Allow users to configure break lengths and other preferences.

## Original Planning Matrix 
|                | **Urgent**                  | **Not Urgent**              |
|----------------|-----------------------------|-----------------------------|
| **Important**  | **Do - (Your MVP)**         | **Schedule - (For V2.0+)**  |
|                | • Timer functionality| • Rewind time |
|                | • Break functionality | • Custom timer length |
|                | • Start/Stop timer | • Auto start/stop |
| **Not Important** | **Delegate - (Use a library)** | **Delete - (Cut it)**   |
|                   | • Making the UI Pretty| • Custom notification sounds |
|                   | • Notifications | • Custom color pallet selector |
|                   | • Sound effects | • Preset timers |

## Youtube Demo
https://www.youtube.com/watch?v=411WE7s-NAI