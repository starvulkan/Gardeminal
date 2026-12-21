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

draw_garden() {
    local slot i r c top left screenRow screenCol plantTop
    local gardenW gardenH gridName colorName

    gardenW=$((PLOTS_PER_ROW * PLOT_W + (PLOTS_PER_ROW - 1) * GAP_W))
    gardenH=$((3 * PLOT_H + 2 * GAP_H))
    left=$((($(tput cols) - gardenW) / 2 + 1))
    top=$((($(tput lines) - gardenH) / 2 + 1))

    for (( slot=0; slot<PLOTS_PER_TERRITORY; slot++ )); do
        i=$(((currentTerritory - 1) * PLOTS_PER_TERRITORY + slot))

        r=$((slot / PLOTS_PER_ROW))
        c=$((slot % PLOTS_PER_ROW))
        screenRow=$((top + r * (PLOT_H + GAP_H)))
        screenCol=$((left + c * (PLOT_W + GAP_W)))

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

    text="Water: $water drops"
    print_at "$h" $((w - ${#text} + 1)) "$text"
}