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

PLOT_PIXELS=16
PLOT_W=16
PLOT_H=8
LOGO_W=103
LOGO_H=15
GAP_W=2
GAP_H=1
PLOTS_PER_ROW=5
PLOTS_PER_TERRITORY=15

logo_position() {
    local gardenH=$((3 * PLOT_H + 2 * GAP_H))

    logoRow=$((($(tput lines) - LOGO_H - gardenH - 3) / 2 + 1))
    logoCol=$((($(tput cols) - LOGO_W) / 2 + 1))
}

draw_logo() {
    local logoRow logoCol

    logo_position
    sprite_at "$logoRow" "$logoCol" "$textLOGOPixel" "$textLOGOPixel_colors"
}

plot_position() {
    local slot="$1"
    local r c left gardenW logoRow logoCol

    gardenW=$((PLOTS_PER_ROW * PLOT_W + (PLOTS_PER_ROW - 1) * GAP_W))
    left=$((($(tput cols) - gardenW) / 2 + 1))
    logo_position

    r=$((slot / PLOTS_PER_ROW))
    c=$((slot % PLOTS_PER_ROW))
    screenRow=$((logoRow + LOGO_H + 2 + r * (PLOT_H + GAP_H)))
    screenCol=$((left + c * (PLOT_W + GAP_W)))
}

draw_tile() {
    local slot="$1"
    local screenRow screenCol gridName colorName

    plot_position "$slot"
    canvas_clear "$PLOT_PIXELS" "$PLOT_PIXELS"

    gridName="$plotSprite"
    colorName="${plotSprite}_colors"
    canvas_add "${!gridName}" "${!colorName}" 0

    if [ -n "$plantSprite" ]; then
        gridName="$plantSprite"
        colorName="${plantSprite}_colors"
        grid_height "${!gridName}"
        canvas_add "${!gridName}" "${!colorName}" $((PLOT_PIXELS - height))
    fi

    canvas_draw "$screenRow" "$screenCol"
}

draw_plot() {
    local slot="$1"
    
    pick_sprites $(((currentTerritory - 1) * PLOTS_PER_TERRITORY + slot))
    draw_tile "$slot"
}

draw_garden() {
    local slot i top left screenRow screenCol plantTop
    local gridName colorName

    for (( slot=0; slot<PLOTS_PER_TERRITORY; slot++ )); do
        draw_plot "$slot"
    done

    draw_logo
    draw_store_button "$FRAME_OFF"
    draw_exit_button "$FRAME_OFF"
    draw_controls_button "$FRAME_OFF"
}

print_at() {
    printf '\e[%d;%dH%s' "$1" "$2" "$3"
}

draw_wallet() {
    local logoRow logoCol middle text="   $coins   "

    logo_position
    ((logoCol < 36)) && return
    middle=$((logoCol / 2))
    sprite_at $((logoRow + 2)) $((middle - 8)) "$coin" "$coin_colors"
    print_at $((logoRow + 11)) $((middle - ${#text} / 2)) "$text"
}

draw_sky() {
    local logoRow logoCol colorName="${sky}_colors"

    logo_position
    ((logoCol < 36)) && return
    sprite_at $((logoRow + 2)) $((logoCol + LOGO_W + (logoCol - 32) / 2)) "${!sky}" "${!colorName}"
}

draw_corners() {
    local w h text timeOfDay left=" " right=" "
    w=$(tput cols)
    h=$(tput lines)

    DHM
    is_day
    if [ "$sky" = "sun" ]; then
        timeOfDay="Day"
    else
        timeOfDay="Night"
    fi

    draw_sky
    draw_wallet
    print_at 1 1 "Coins: $coins   "

    printf -v text '        Day %d %02d:%02d %s (%s)' "$gameDay" "$gameHours" "$gameMinutes" "$timeOfDay" "$mode"
    print_at 1 $((w - ${#text} + 1)) "$text"

    ((currentTerritory > 1)) && left="<"
    ((currentTerritory < territories)) && right=">"
    text="$left Territory $currentTerritory of $territories $right"
    print_at 1 $(((w - ${#text}) / 2 + 1)) "$text"

    text="Seeds: Sunflower $seeds_sunflower | Rose $seeds_rose | Cactus $seeds_cactus | Aloe $seeds_aloe | Palm $seeds_palm"
    print_at "$h" 1 "$text"

    text="   Water: $water drops"
    print_at "$h" $((w - ${#text} + 1)) "$text"
}

FRAME_ON=$'\e[48;2;255;220;80m'
FRAME_OFF=$'\e[0m'
STORE_BUTTON=15
EXIT_BUTTON=16
CONTROLS_BUTTON=17

draw_controls_button() {
    local color="$1" text="  Controls (or press C)  "

    [ "$color" = "$FRAME_ON" ] && color+=$'\e[30m'
    print_at "$(($(tput lines) - 1))" $(($(tput cols) / 2 - 41)) "${color}${text}${RESET}"
}

draw_exit_button() {
    local color="$1" text="  Exit (or press Q)  "

    [ "$color" = "$FRAME_ON" ] && color+=$'\e[30m'
    print_at "$(($(tput lines) - 1))" $(($(tput cols) / 2 + 18)) "${color}${text}${RESET}"
}

draw_store_button() {
    local color="$1" text="  Store (or press S to open)  "

    [ "$color" = "$FRAME_ON" ] && color+=$'\e[30m'
    print_at "$(($(tput lines) - 1))" $((($(tput cols) - ${#text}) / 2 + 1)) "${color}${text}${RESET}"
}

draw_frame() {
    local slot="$1" color="$2"
    local screenRow screenCol row bar

    if ((slot == STORE_BUTTON)); then
        draw_store_button "$color"
        return
    fi

    if ((slot == EXIT_BUTTON)); then
        draw_exit_button "$color"
        return
    fi

    if ((slot == CONTROLS_BUTTON)); then
        draw_controls_button "$color"
        return
    fi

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
        s|S)    key="store" ;;
        a|A)    key="all" ;;
        h|H)    key="harvest" ;;
        c|C)    key="controls" ;;
        m|M)    key="mode" ;;
        t|T)    key="skip" ;;
        y|Y)    key="yes" ;;
        q|Q)    key="quit" ;;
        *)      key="other" ;;
    esac
}

move_frame() {
    local oldPlot="$currentPlot"

    if ((currentPlot >= STORE_BUTTON)); then
        case "$1" in
            up)  currentPlot="$lastPlot" ;;
            left)
                if ((currentPlot == EXIT_BUTTON)); then
                    currentPlot="$STORE_BUTTON"
                else
                    currentPlot="$CONTROLS_BUTTON"
                fi
                ;;
            right)
                if ((currentPlot == CONTROLS_BUTTON)); then
                    currentPlot="$STORE_BUTTON"
                else
                    currentPlot="$EXIT_BUTTON"
                fi
                ;;
        esac 
    else
        case "$1" in
            up)  ((currentPlot >= PLOTS_PER_ROW)) && currentPlot=$((currentPlot - PLOTS_PER_ROW)) ;;
            down)
                if ((currentPlot + PLOTS_PER_ROW < PLOTS_PER_TERRITORY)); then
                    currentPlot=$((currentPlot + PLOTS_PER_ROW))
                else
                    lastPlot="$currentPlot"
                    currentPlot="$STORE_BUTTON"
                fi
                ;;
            left)  ((currentPlot % PLOTS_PER_ROW > 0)) && currentPlot=$((currentPlot - 1)) ;;
            right) ((currentPlot % PLOTS_PER_ROW < PLOTS_PER_ROW - 1)) && currentPlot=$((currentPlot + 1)) ;;
        esac
    fi

    if ((currentPlot != oldPlot)); then
        draw_frame "$oldPlot" "$FRAME_OFF"
        draw_frame "$currentPlot" "$FRAME_ON"
    fi
}