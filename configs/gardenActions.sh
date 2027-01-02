# hehe yayyy its finally time for some game message writing! :D

tick() {
    local oldTime="$game_time"
    update_clock
    update_plants "$oldTime"
}

print_center() {
    local row="$1" text="$2" width pad
    width=$(tput cols)
    pad=$(((width - ${#text}) / 2))
    ((pad < 0)) && pad=0

    printf -v text '%*s%s' "$pad" '' "$text"
    printf -v text "%-${width}.${width}s" "$text"
    print_at "$row" 1 "$text"
}

show_message() {
    print_center 2 "$1"
}

plant_seed() {
    local i="$1" type="$2"
    local seedVar="seeds_$type"

    if ((${!seedVar} < 1)); then
        show_message "You can't make $type seeds appear out of thin air!"
        return
    fi

    printf -v "$seedVar" '%d' $((${!seedVar} - 1))
    plot_plantStatus[i]="$type"
    plot_growth[i]=0
    plot_lastWatered[i]="$game_time"
    show_message "Congrats! $type is sure to bring prosperous times to your garden!"
}

water_plot() {
    local i="$1"
    plant_info "${plot_plantStatus[i]}"

    if ((water < droplets)); then
        show_message "You're lacking water droplets! You need $droplets, and you just have $water..."
        return
    fi
    
    water=$((water - droplets))
    plot_lastWatered[i]="$game_time"
    show_message "Watered! That's -$droplets droplets."
}

clear_plot() {
    local i="$1"

    plot_plantStatus[i]="empty"
    plot_growth[i]=0
    plot_lastWatered[i]=0
    show_message "You've cleaned your crime to plant life. To allow your redemption, the plot is now free again."
}

choose_seed() {
    local i="$1"

    show_message "Add: [1] Sunflower ($seeds_sunflower)  [2] Rose ($seeds_rose)  [3] Cactus ($seeds_cactus)  [4] Aloe ($seeds_aloe)  [5] Palm ($seeds_palm)"
    read_key || return

    case "$key" in 
        1) plant_seed "$i" "sunflower" ;;
        2) plant_seed "$i" "rose" ;;
        3) plant_seed "$i" "cactus" ;;
        4) plant_seed "$i" "aloe" ;;
        5) plant_seed "$i" "palm" ;;
        *) show_message "Mind has been changed." ;;
    esac
}

buy_plot() {
    local i="$1"
    local price=$((5 * 2 ** (currentTerritory - 1)))

    show_message "Use the incredible amount of $price coins to buy this plot? [y/n]"
    read_key || return

    if [ "$key" != "yes" ]; then
        show_message "How dare you change your mind!!"
    elif ((coins < price)); then
        show_message "Did you fail math?! $coins isn't greater or equal to $price bro..."
    else
        coins=$((coins - price))
        plot_ownershipStatus[i]="owned"
        show_message "This is your plot now! Yay!"
    fi
}

plot_action() {
    local i=$(((currentTerritory - 1) * PLOTS_PER_TERRITORY + currentPlot))

    ((currentPlot == EXIT_BUTTON)) && exit 0

    if ((currentPlot == CONTROLS_BUTTON)); then
        open_controls
        return
    fi

    if ((currentPlot == STORE_BUTTON)); then
        open_store
        return
    fi
    
    tick

    if [ "${plot_ownershipStatus[i]}" = "locked" ]; then
        buy_plot "$i"
    elif [ "${plot_plantStatus[i]}" = "empty" ]; then
        choose_seed "$i"
    else
        plant_health "$i"
        case "$health" in
            dead)  clear_plot "$i" ;;
            thirsty|wilted)  water_plot "$i" ;;
            *)  show_message "This plant wants no water rn!" ;;
        esac
    fi

    draw_plot "$currentPlot"
    rescue_player
    draw_corners
}

harvest_whole() {
    local i="$1" item="$2"

    show_message "Harvest the whole $plantName? The plot will now be empty [y/n]"
    read_key || return

    if [ "$key" != "yes" ]; then
        show_message "Mind has been changed..."
        return
    fi

    printf -v "$item" '%d' $((${!item} + 1))
    plot_plantStatus[i]="empty"
    plot_growth[i]=0
    show_message "Harvested! Now you can do business with it at the shop! :D"
}

harvest_part() {
    local i="$1" item="$2" count="$3" newGrowth="$4"

    printf -v "$item" '%d' $((${!item} + count))
    plot_growth[i]="$newGrowth"
    show_message "Harvested $count! The rest of your $plantName sticks around and will keep growing!"
}

harvest_plot() {
    local i=$(((currentTerritory - 1) * PLOTS_PER_TERRITORY + currentPlot))
    local whole part="" count=1 newGrowth=0

    ((currentPlot >= STORE_BUTTON)) && return
    tick

    if [ "${plot_plantStatus[i]}" = "empty" ]; then
        show_message "You can't harvest air, bro..."
        return
    fi

    plant_health "$i"
    plant_stage "$i"

    if [ "$health" = "dead" ] || [ "$health" = "wilted" ]; then
        show_message "You can't harvest a $health plant! Have you lost your mind?!?"
    elif [ "$stage" = "sprout" ]; then
        show_message "This plant is too young to harvest"
    else
        whole="harvested_${stage}${plantName}"

        case "$stage" in
            grown)
                if ((sellPartial > 0)); then
                    part="harvested_part$plantName"
                    newGrowth="$toYoung"
                fi
                ;;
            flowers)
                whole="harvested_cactusFlowers"
                ;;
            coconuts)
                whole="harvested_palmCoconuts"
                part="harvested_coconuts"
                count=2
                newGrowth=$((toYoung + toGrown + coconutsI - coconutsII))
                ;;
        esac

        if [ -z "$part" ]; then
            harvest_whole "$i" "$whole"
        else
            show_message "[1] Harvest the plant partially & keep it | [2] Harvest the whole plant"
            read_key || return
            case "$key" in
                1) harvest_part "$i" "$part" "$count" "$newGrowth" ;;
                2) harvest_whole "$i" "$whole" ;;
                *) show_message "Mind has been changed" ;;
            esac
        fi
    fi

    draw_plot "$currentPlot"
    draw_corners
}

# foolproofing
rescue_player() {
    local i slot

    ((coins >= 10)) && return
    ((seeds_sunflower + seeds_rose + seeds_cactus + seeds_aloe + seeds_palm > 0)) && return

    for (( i=0; i<${#plot_plantStatus[@]}; i++ )); do
        [ "${plot_plantStatus[i]}" = "empty" ] && continue
        plant_health "$i"
        [ "$health" != "dead" ] && return
    done

    for (( slot=0; slot<PLOTS_PER_TERRITORY; slot++ )); do
        market_info "$slot"
        ((${!sellVar} > 0)) && return
    done

    seeds_sunflower=1
    water=$((water + 3))
    show_message "Nicely done pal, you're broke! You can't escape reality huh... Here's 1 free sunflower seed and 3 water drops to save you."
}

go_to_territory() {
    draw_frame "$currentPlot" "$FRAME_OFF"

    currentTerritory="$1"
    currentPlot="$2"

    tick
    draw_garden
    draw_corners
    draw_frame "$currentPlot" "$FRAME_ON"
}

move_garden() {
    local column=$((currentPlot % PLOTS_PER_ROW))
    local lastColumn=$((PLOTS_PER_ROW - 1))

    if ((currentPlot >= STORE_BUTTON)); then
        move_frame "$1"
    elif [ "$1" = "right" ] && ((column == lastColumn && currentTerritory < territories)); then
        go_to_territory $((currentTerritory + 1)) $((currentPlot - lastColumn))
    elif [ "$1" = "left" ] && ((column == 0 && currentTerritory > 1)); then
        go_to_territory $((currentTerritory - 1)) $((currentPlot + lastColumn))
    else
        move_frame "$1"
    fi
}

skip_time() {
    local oldTime

    if [ "$mode" != "fast" ]; then
        show_message "You can only skip time in fast mode bro, it's in the name!"
        return
    fi

    tick
    oldTime="$game_time"
    skip_phase
    update_plants "$oldTime"

    draw_garden
    draw_corners
    draw_frame "$currentPlot" "$FRAME_ON"

    if [ "$sky" = "sun" ]; then
        show_message "Good morning fellow player! It's day $gameDay!"
    else
        show_message "The sun went downnn"
    fi
}

switch_mode() {
    if [ "$mode" = "fast" ]; then
        mode="realistic"
        show_message "Realistic time mode: time moves like in real life!"
    else
        mode="fast"
        show_message "Fast time mode: you gain time control! press T to skip to the next sunrise or sunset!"
    fi

    draw_corners
}

