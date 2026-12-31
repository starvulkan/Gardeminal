MIN_COLS=105
MIN_LINES=48

fullscreen_notice() {
    local seconds=10 cols lines middle

    while ((seconds > 0)); do
        cols=$(tput cols)
        lines=$(tput lines)
        middle=$((lines / 2))

        clear
        print_center $((middle - 2)) "Use fullscreen for the best experience :D"

        if ((cols < MIN_COLS || lines < MIN_LINES)); then
            print_center "$middle" "Your window is too smol [$cols x $lines] (you need $MIN_COLS x $MIN_LINES)"
            print_center $((middle + 2)) "Make it bigger, or zoom out with [Ctrl] & [-]"
            seconds=10
            sleep 1
        else
            print_center "$middle" "Starting in $seconds..."
            print_center $((middle + 2)) "Press any key to skipp!"
            read -r -s -n 1 -t 1 && break
            seconds=$((seconds - 1))
        fi
    done

    clear
}

dim_colors() {
    local colors="$1" level="$2"
    local key rgb r g b
    dimmed=""

    while read -r key rgb _; do
        [ -z "$key" ] && continue
        IFS=';' read -r r g b <<< "$rgb"
        dimmed+="$key $((r * level / 100));$((g * level / 100));$((b * level / 100))"$'\n'
    done <<< "$colors"
}

fade() {
    local direction="$1" row="$2" col="$3" grid="$4" colors="$5"
    local step level

    for (( step=0; step<=100; step+=10 )); do
        level="$step"
        [ "$direction" = "out" ] && level=$((100 - step))
        dim_colors "$colors" "$level"
        sprite_at "$row" "$col" "$grid" "$dimmed"
        sleep 0.03
    done
}

play_intro() {
    local row col logoRow logoCol

    row=$((($(tput lines) - 15) / 2))
    col=$((($(tput cols) - 19) / 2))
    fade "in" "$row" "$col" "$LOGO_PIXEL" "$LOGO_PIXEL_colors"
    sleep 1
    fade "out" "$row" "$col" "$LOGO_PIXEL" "$LOGO_PIXEL_colors"
    clear

    logo_position
    fade "in" "$logoRow" "$logoCol" "$textLOGOPixel" "$textLOGOPixel_colors"
}

draw_menu() {
    local n text logoRow logoCol
    logo_position

    for (( n=0; n<${#menuItems[@]}; n++ )); do
        text="${menuItems[n]}"
        ((n == menuItem)) && text=">  $text  <"
        print_center $((logoRow + LOGO_H + 4 + n * 2)) "$text"
    done
}

title_menu() {
    local menuItem=0 menuItems=("New garden" "Quit")
    [ -f "$SAVE_FILE" ] && menuItems=("Continue" "New garden" "Quit")

    draw_menu

    while read_key; do
        show_message ""
        case "$key" in
            up)  ((menuItem > 0)) && menuItem=$((menuItem - 1)) ;;
            down)  ((menuItem < ${#menuItems[@]} - 1)) && menuItem=$((menuItem + 1)) ;;
            quit)  exit 0 ;;
            select)
                menuChoice="${menuItems[menuItem]}"
                [ "$menuChoice" = "Quit" ] && exit 0
                [ "$menuChoice" = "Continue" ] && return
                [ ! -f "$SAVE_FILE" ] && return

                show_message "This deletes your current garden FOREVER. Are you sure?? [y/n]"
                read_key
                [ "$key" = "yes" ] && return
                show_message ""
                ;;
        esac 
        draw_menu
    done
}