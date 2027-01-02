#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

source graphicsASCII/spriteColors.sh
source graphicsASCII/spritePixelASCII.sh
source graphicsASCII/textLOGOPixel.sh
source graphicsASCII/logoPixel.sh
source configs/save_system.sh
source configs/drawSprites.sh
source configs/gameClock.sh
source configs/plantLogic.sh
source configs/gardenScreen.sh
source configs/gardenActions.sh
source configs/storeScreen.sh
source configs/sellScreen.sh
source configs/introScreen.sh
source configs/controlsScreen.sh

gameStarted="no"

clean_exit() {
    [ "$gameStarted" = "yes" ] && save_garden
    printf '%s' "$RESET"
    tput cnorm
    tput rmcup
}

start_game() {
    if [ "$menuChoice" = "Continue" ]; then
        load_garden
        [ "$mode" = "fast" ] && real_time=$(date +%s)
    else
        new_garden
    fi

    currentPlot=0
    gameStarted="yes"
    tick
    save_garden
}

play_game() {

    if [ "$menuChoice" = "New garden" ]; then
        draw_controls
        read_key
    fi

    clear
    draw_garden
    draw_corners
    draw_frame "$currentPlot" "$FRAME_ON"

    while read_key; do
        case "$key" in
            quit)  break ;;
            select)  plot_action ;;
            harvest)  harvest_plot ;;
            skip)  skip_time ;;
            store)  open_store ;;
            mode)  switch_mode ;;
            controls)  open_controls ;;
            up|down|left|right)
                show_message ""
                move_garden "$key"
                tick
                draw_corners
                continue
                ;;
            *)  continue ;;
        esac 
        save_garden
    done
}

trap clean_exit EXIT
trap 'exit 1' INT TERM HUP

tput smcup
tput civis

fullscreen_notice
play_intro
title_menu
start_game
play_game
