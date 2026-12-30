market_info() {
    local slot="$1"
    local type="${SHOP_ITEMS[slot % 5]}"
    plant_info "$type"

    case "$slot" in
        [0-4])
            sellVar="harvested_young$plantName"
            sellName="Young $plantName"
            sellPrice="$sellYoung"
            sellSprite="${type}_young"
            ;;
        [5-9])
            sellVar="harvested_grown$plantName"
            sellName="Grown $plantName"
            sellPrice="$sellGrown"
            sellSprite="${type}_grown"
            ;;
        11|13)
            sellVar="harvested_part$plantName"
            sellName="Part of $plantName"
            sellPrice="$sellPartial"
            sellSprite="${type}_grown"
            ;;
        12)
            sellVar="harvested_cactusFlowers"
            sellName="Cactus w/flowers"
            sellPrice="$sellFlowered"
            sellSprite="cactus_flowers"
            ;;
        10)
            plant_info "palm"
            sellVar="harvested_coconuts"
            sellName="Coconut"
            sellPrice="$coconut"
            sellSprite="palm_coconuts"
            ;;
        14)
            sellVar="harvested_palmCoconuts"
            sellName="Palm w/coconuts"
            sellPrice="$palmCoconut"
            sellSprite="palm_coconuts"
            ;;
    esac
}

draw_market_item() {
    local slot="$1"
    market_info "$slot"

    if ((${!sellVar} > 0)); then
        plotSprite="dry_plot"
        plantSprite="$sellSprite"
    else
        plotSprite="empty_plot"
        plantSprite=""
    fi

    draw_tile "$slot"
}

draw_market_panel() {
    market_info "$currentPlot"
    print_center $(($(tput lines) - 1)) "$sellName: ${!sellVar} | $sellPrice coins each | Space: sell 1 | A: sell all | Q: go back"
}

draw_market() {
    local slot

    clear
    draw_logo
    for (( slot=0; slot<PLOTS_PER_TERRITORY; slot++ )); do 
        draw_market_item "$slot"
    done

    draw_frame "$currentPlot" "$FRAME_ON"
    draw_market_panel
    draw_corners
}

sell_items() {
    local count="$1" owned
    market_info "$currentPlot"
    owned="${!sellVar}"

    if ((owned < 1)); then
        show_message "You have none of these to do some business with..."
        return
    fi

    [ "$count" = "all" ] && count="$owned"

    printf -v "$sellVar" '%d' $((owned - count))
    coins=$((coins + sellPrice * count))
    show_message "Sold $count x $sellName for $((sellPrice * count)) coins!"
    draw_market_item "$currentPlot"
}

open_market() {
    local currentPlot=0
    draw_market

    while read_key; do
        show_message ""
        
        case "$key" in
            quit)  break ;;
            select)  sell_items 1 ;;
            all)  sell_items "all" ;;
            up|left|right)  move_frame "$key" ;;
            down)  ((currentPlot < 10)) && move_frame "$key" ;;
        esac
        draw_market_panel
        draw_corners
    done

    draw_store
}