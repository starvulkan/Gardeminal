SHOP_ITEMS=(sunflower rose cactus aloe palm water territory)
SHOP_SLOTS=(0 1 2 3 4 6 8)

shop_info() {
    local item="${SHOP_ITEMS[$1]}"

    case "$item" in
        water)
            itemName="Water"
            itemPrice=1
            itemOwned="$water"
            itemSprite="water_drop"
            ;;
        territory)
            itemName="New territory"
            itemPrice=$((100 * 2 ** (territories - 1)))
            itemOwned="$territories"
            itemSprite="empty_plot"
            ;;
        *)
            local seedVar="seeds_$item"
            plant_info "$item"
            itemName="$item seeds"
            itemPrice="$seedPrice"
            itemOwned="${!seedVar}"
            itemSprite="seedbag_$item"
            ;;
    esac
}

draw_panel() {
    local screenRow screenCol

    plot_position 10
    shop_info "$shopItem"

    print_center $((screenRow + 1)) "$itemName"
    print_center $((screenRow + 3)) "Price: $itemPrice coins | You have: $itemOwned"
    print_center $((screenRow + 5)) "Amount: $amount | Total: $((itemPrice * amount)) coins"
    print_center $((screenRow + 7)) "Left/Right: item | Up/Down: amount | Space: buy | S: sell | Q: go back"
}

draw_store() {
    local n screenRow screenCol colorName

    clear
    draw_logo
    for (( n=0; n<${#SHOP_ITEMS[@]}; n++ )); do 
        shop_info "$n"
        plot_position "${SHOP_SLOTS[n]}"
        colorName="${itemSprite}_colors"
        sprite_at "$screenRow" "$screenCol" "${!itemSprite}" "${!colorName}"
    done

    draw_frame "${SHOP_SLOTS[shopItem]}" "$FRAME_ON"
    draw_panel
    draw_corners
}

select_item() {
    local new="$1"
    ((new < 0 || new >= ${#SHOP_ITEMS[@]})) && return

    draw_frame "${SHOP_SLOTS[shopItem]}" "$FRAME_OFF"
    shopItem="$new"
    amount=1
    draw_frame "${SHOP_SLOTS[shopItem]}" "$FRAME_ON"
}

change_amount() {
    local new=$((amount + $1))
    [ "${SHOP_ITEMS[shopItem]}" = "territory" ] && return
    ((new >= 1 && new <= 99)) && amount="$new"
}

add_territory() {
    local slot i
    territories=$((territories + 1))

    for (( slot=0; slot<PLOTS_PER_TERRITORY; slot++ )); do
        i=$(((territories - 1) * PLOTS_PER_TERRITORY + slot))
        plot_territory[i]="$territories"
        plot_row[i]=$((slot / PLOTS_PER_ROW + 1))
        plot_column[i]=$((slot % PLOTS_PER_ROW + 1))
        plot_ownershipStatus[i]="locked"
        plot_plantStatus[i]="empty"
        plot_growth[i]=0
        plot_lastWatered[i]=0
    done
}

buy_item() {
    local item="${SHOP_ITEMS[shopItem]}" total seedVar
    shop_info "$shopItem"
    total=$((itemPrice * amount))

    if ((coins < total)); then
        show_message "You can't afford this! You need $total coins, and you JUST have $coins..."
        return
    fi

    coins=$((coins - total))
    case "$item" in
        water) water=$((water + amount)) ;;
        territory) add_territory ;;
        *)
            seedVar="seeds_$item"
            printf -v "$seedVar" '%d' $((${!seedVar} + amount))
            ;;
    esac

    show_message "You have successfully purchased $amount x $itemName for $total coins!!"
    amount=1
}

# open sesame!
open_store() {
    local shopItem=0 amount=1
    draw_store

    while read_key; do
        show_message ""
        case "$key" in
            quit)  break ;;
            left)  select_item $((shopItem - 1)) ;;
            right)  select_item $((shopItem + 1)) ;;
            up)  change_amount 1 ;;
            down)  change_amount -1 ;;
            select)  buy_item ;;
            store)  open_market ;;
        esac
        draw_panel
        draw_corners
    done

    tick
    clear
    draw_garden
    rescue_player
    draw_corners
    draw_frame "$currentPlot" "$FRAME_ON"
}