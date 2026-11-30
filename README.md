# TUI-Pomodoro

## Project Goal
Create a simple easy to use pomodoro TUI application in Bash

## MVP Scope
Ability to start a pomodoro session of 30 minutes and a break of 5 minutes and the ability to start/stop/reset the timer.

## Future Plans
Customization for the application, notifications, sound effects 

## Tech Stack
Bash
Bash TUI toolkit

## Running
Run `bash main.sh` in a terminal and press Enter to start a work session followed by a 5-minute break. Work sessions default to 30 minutes; press `e` on the welcome screen to set a length from 1 to 999 minutes. Press Space to stop or resume the timer, `r` to reset the current work or break countdown, or `q` to quit. Resetting preserves whether the timer is stopped or running. During work, press `b` to take an additional 5-minute break and then return to the remaining work time.

The prompt module from [Bash TUI Toolkit](https://github.com/timo-reymann/bash-tui-toolkit) version 1.10.3 is included in `lib/`, so no download is needed at runtime.

## Eisenhower Matrix & System Diagram
 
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


![alt text](image.png)