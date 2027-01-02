CONTROL_SPRITES=(dry_plot watering_can shovel rose_grown coin sprout)

CONTROL_TEXTS=(
    "ARROWS|Navigate the garden. Move past|the edge to switch territory"
    "SPACE or ENTER|Add plants, water them, buy plots|Also selects menu options"
    "SPACE on a dead plant|Clears the plot|so you can use it again"
    "H|Harvest a plant|Some let you harvest partially"
    "S|Open the store|In the store, S to sell"
    "T and M|T skips time (only in fast mode)|M switches realistic/fast mode"
)

draw_controls() {
    local n x y title line1 line2 spriteName colorName logoRow logoCol

    clear
    draw_logo
    logo_position

    for (( n=0; n<${#CONTROL_SPRITES[@]}; n++ )); do 
        x=$((($(tput cols) - 102) / 2 + 1 + n % 2 * 52))
        y=$((logoRow + LOGO_H + 2 + n / 2 * 9))

        spriteName="${CONTROL_SPRITES[n]}"
        colorName="${spriteName}_colors"
        grid_height "${!spriteName}"
        sprite_at $((y + (16 - height) / 4)) "$x" "${!spriteName}" "${!colorName}"

        IFS='|' read -r title line1 line2 <<< "${CONTROL_TEXTS[n]}"
        print_at $((y + 2)) $((x + 18)) "$title"
        print_at $((y + 4)) $((x + 18)) "$line1"
        print_at $((y + 5)) $((x + 18)) "$line2"
    done

    print_center $(($(tput lines) - 1)) "Press any key to go back!"
}

open_controls() {
    draw_controls
    read_key

    tick
    clear
    draw_garden
    draw_corners
    draw_frame "$currentPlot" "$FRAME_ON"
}

