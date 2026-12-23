pick_sprites() {
    local i="$1"

    if [ "${plot_ownershipStatus[i]}" = "locked" ]; then
        plotSprite="empty_plot"
        plantSprite=""
        return
    fi

    if [ "${plot_plantStatus[i]}" = "empty" ]; then
        plotSprite="dry_plot"
        plantSprite=""
        return
    fi

    plant_health "$i"
    plant_stage "$i"

    if [ "$health" = "healthy" ]; then
        plotSprite="wet_plot"
    else
        plotSprite="dry_plot"
    fi

    if [ "$health" = "dead" ]; then
        plantSprite="dead"
    elif [ "$health" = "wilted" ]; then
        plantSprite="wilted"
    elif [ "$stage" = "sprout" ]; then
        plantSprite="sprout"
    else
        plantSprite="${plot_plantStatus[i]}_${stage}"
    fi
}

PLOT_W=32
PLOT_H=16
GAP_W=2
GAP_H=1
PLOTS_PER_ROW=5
PLOTS_PER_TERRITORY=15

plot_position() {
    local slot="$1"
    local r c top left gardenW gardenH

    gardenW=$((PLOTS_PER_ROW * PLOT_W + (PLOTS_PER_ROW - 1) * GAP_W))
    gardenH=$((3 * PLOT_H + 2 * GAP_H))
    left=$((($(tput cols) - gardenW) / 2 + 1))
    top=$((($(tput lines) - gardenH) / 2 + 1))

    r=$((slot / PLOTS_PER_ROW))
    c=$((slot % PLOTS_PER_ROW))
    screenRow=$((top + r * (PLOT_H + GAP_H)))
    screenCol=$((left + c * (PLOT_W + GAP_W)))
}

draw_plot() {
    local slot="$1"
    local i screenRow screenCol plantTop gridName colorName

    i=$(((currentTerritory - 1) * PLOTS_PER_TERRITORY + slot))

    plot_position "$slot"

    pick_sprites "$i"

    gridName="$plotSprite"
    colorName="${plotSprite}_colors"
    sprite_at "$screenRow" "$screenCol" "${!gridName}" "${!colorName}"

    if [ -n "$plantSprite" ]; then
        gridName="$plantSprite"
        colorName="${plantSprite}_colors"
        grid_height "${!gridName}"
        plantTop=$((screenRow + PLOT_H - height))
        sprite_at "$plantTop" "$screenCol" "${!gridName}" "${!colorName}"
    fi
}

draw_garden() {
    local slot i top left screenRow screenCol plantTop
    local gridName colorName

    for (( slot=0; slot<PLOTS_PER_TERRITORY; slot++ )); do
        draw_plot "$slot"
    done
}

print_at() {
    printf '\e[%d;%dH%s' "$1" "$2" "$3"
}

draw_corners() {
    local w h text timeOfDay
    w=$(tput cols)
    h=$(tput lines)

    DHM
    is_day
    if [ "$sky" = "sun" ]; then
        timeOfDay="Day"
    else
        timeOfDay="Night"
    fi

    print_at 1 1 "Coins: $coins"

    printf -v text 'Day %d %02d:%02d %s' "$gameDay" "$gameHours" "$gameMinutes" "$timeOfDay"
    print_at 1 $((w - ${#text} + 1)) "$text"

    text="Seeds Sunflower $seeds_sunflower | Rose $seeds_rose | Cactus $seeds_cactus | Aloe $seeds_aloe | Palm $seeds_palm"
    print_at "$h" 1 "$text"

    text="   Water: $water drops"
    print_at "$h" $((w - ${#text} + 1)) "$text"
}

FRAME_ON=$'\e[48;2;255;220;80m'
FRAME_OFF=$'\e[0m'

draw_frame() {
    local slot="$1" color="$2"
    local screenRow screenCol row bar

    plot_position "$slot"
    printf -v bar '%*s' $((PLOT_W + 2 * GAP_W)) ''

    print_at $((screenRow - 1)) $((screenCol - 2)) "${color}${bar}${RESET}"
    print_at $((screenRow + PLOT_H)) $((screenCol - 2)) "${color}${bar}${RESET}"

    for (( row=screenRow; row<screenRow+PLOT_H; row++ )); do
        print_at "$row" $((screenCol - 2)) "${color}  ${RESET}"
        print_at "$row" $((screenCol + PLOT_W)) "${color}  ${RESET}"
    done
}

# fun with keys! not keys like in unlocking lil guys, but like arrow keys on your keyboard! (wtf am i saying rn sighh back to the psych ward i go)
read_key() {
    local char rest=""

    IFS= read -r -s -n 1 char || return 1

    if [ "$char" = $'\e' ]; then
        IFS= read -r -s -n 2 -t 1 rest
    fi

    case "$char$rest" in
        $'\e[A'|$'\eOA') key="up" ;;
        $'\e[B'|$'\eOB') key="down" ;;
        $'\e[C'|$'\eOC') key="right" ;;
        $'\e[D'|$'\eOD') key="left" ;;
        " "|"") key="select" ;;
        [1-5])  key="$char" ;;
        q|Q)    key="quit" ;;
        *)      key="other" ;;
    esac
}

move_frame() {
    local oldPlot="$currentPlot"

    case "$1" in
        up)  ((currentPlot >= PLOTS_PER_ROW)) && currentPlot=$((currentPlot - PLOTS_PER_ROW)) ;;
        down)  ((currentPlot + PLOTS_PER_ROW < PLOTS_PER_TERRITORY)) && currentPlot=$((currentPlot + PLOTS_PER_ROW)) ;;
        left)  ((currentPlot % PLOTS_PER_ROW > 0)) && currentPlot=$((currentPlot - 1)) ;;
        right)  ((currentPlot % PLOTS_PER_ROW < PLOTS_PER_ROW - 1)) && currentPlot=$((currentPlot + 1)) ;;
    esac

    if ((currentPlot != oldPlot)); then
        draw_frame "$oldPlot" "$FRAME_OFF"
        draw_frame "$currentPlot" "$FRAME_ON"
    fi
}