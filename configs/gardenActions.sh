# hehe yayyy its finally time for some game message writing! :D

tick() {
    local oldTime="$game_time"
    update_clock
    update_plants "$oldTime"
}

print_center() {
    local row="$1" text="$2" width=100
    printf -v text '%*s%s' $(((width - ${#text}) / 2)) '' "$text"
    printf -v text "%-${width}s" "$text"
    print_at "$row" $((($(tput cols) - width) / 2 + 1)) "$text"
}

show_message() {
    print_center 1 "$1"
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
    draw_corners
}

