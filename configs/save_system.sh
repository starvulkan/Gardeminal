DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/gardeminal"
SAVE_FILE="$DATA_DIR/garden.dat"

new_garden(){
    local i

    currentTerritory=1

    # game data
    version=1
    game_time=21600
    real_time=$(date +%s)
    mode="realistic"

    # seed inventory
    seeds_sunflower=0
    seeds_rose=0
    seeds_cactus=0
    seeds_aloe=0
    seeds_palm=0

    # young harvested items
    harvested_youngSunflower=0
    harvested_youngRose=0
    harvested_youngCactus=0
    harvested_youngAloe=0
    harvested_youngPalm=0

    # grown harvested items
    harvested_grownSunflower=0
    harvested_grownRose=0
    harvested_grownCactus=0
    harvested_grownAloe=0
    harvested_grownPalm=0

    # misc. harvested items
    harvested_cactusFlowers=0
    harvested_partRose=0
    harvested_partAloe=0
    harvested_coconuts=0
    harvested_palmCoconuts=0

    # other things in inventory
    water=0
    territories=1
    coins=30

    # plots
    plot_territory=()
    plot_row=()
    plot_column=()
    plot_ownershipStatus=()
    plot_plantStatus=()
    plot_growth=()
    plot_lastWatered=()

    # plot 1, t1
    plot_territory[0]=1
    plot_row[0]=1
    plot_column[0]=1
    plot_ownershipStatus[0]="owned"
    plot_plantStatus[0]="empty"
    plot_growth[0]=0
    plot_lastWatered[0]=0

    # default settings for every other plot at start
    for i in {1..14}; do 
        plot_territory[i]=1 
        plot_ownershipStatus[i]="locked" 
        plot_plantStatus[i]="empty" 
        plot_growth[i]=0 
        plot_lastWatered[i]=0; 
    done

    # plot specific configs (aka my demise as a lazy non-lazy dev)
    plot_row[1]=1
    plot_column[1]=2

    plot_row[2]=1
    plot_column[2]=3

    plot_row[3]=1
    plot_column[3]=4

    plot_row[4]=1
    plot_column[4]=5

    plot_row[5]=2
    plot_column[5]=1

    plot_row[6]=2
    plot_column[6]=2

    plot_row[7]=2
    plot_column[7]=3

    plot_row[8]=2
    plot_column[8]=4

    plot_row[9]=2
    plot_column[9]=5

    plot_row[10]=3
    plot_column[10]=1

    plot_row[11]=3
    plot_column[11]=2

    plot_row[12]=3
    plot_column[12]=3

    plot_row[13]=3
    plot_column[13]=4

    plot_row[14]=3
    plot_column[14]=5
}

save_garden(){
    local tmp="$SAVE_FILE.tmp"
    local i

    mkdir -p "$DATA_DIR"

    {
        printf 'version=1\n'
        printf 'game_time=%s\n' "$game_time"
        printf 'real_time=%s\n' "$real_time"
        printf 'mode=%s\n' "$mode"
        
        printf 'seeds_sunflower=%s\n' "$seeds_sunflower"
        printf 'seeds_rose=%s\n' "$seeds_rose"
        printf 'seeds_cactus=%s\n' "$seeds_cactus"
        printf 'seeds_aloe=%s\n' "$seeds_aloe"
        printf 'seeds_palm=%s\n' "$seeds_palm"

        printf 'harvested_youngSunflower=%s\n' "$harvested_youngSunflower"
        printf 'harvested_youngRose=%s\n' "$harvested_youngRose"
        printf 'harvested_youngCactus=%s\n' "$harvested_youngCactus"
        printf 'harvested_youngAloe=%s\n' "$harvested_youngAloe"
        printf 'harvested_youngPalm=%s\n' "$harvested_youngPalm"

        printf 'harvested_grownSunflower=%s\n' "$harvested_grownSunflower"
        printf 'harvested_grownRose=%s\n' "$harvested_grownRose"
        printf 'harvested_grownCactus=%s\n' "$harvested_grownCactus"
        printf 'harvested_grownAloe=%s\n' "$harvested_grownAloe"
        printf 'harvested_grownPalm=%s\n' "$harvested_grownPalm"

        printf 'harvested_cactusFlowers=%s\n' "$harvested_cactusFlowers"
        printf 'harvested_partRose=%s\n' "$harvested_partRose"
        printf 'harvested_partAloe=%s\n' "$harvested_partAloe"
        printf 'harvested_coconuts=%s\n' "$harvested_coconuts"
        printf 'harvested_palmCoconuts=%s\n' "$harvested_palmCoconuts"

        printf 'water=%s\n' "$water"
        printf 'territories=%s\n' "$territories"
        printf 'coins=%s\n' "$coins"

        for (( i=0; i<${#plot_territory[@]}; i++ )); do
            printf 'plot|%s|%s|%s|%s|%s|%s|%s|%s\n' "$i" "${plot_territory[i]}" "${plot_row[i]}" "${plot_column[i]}" "${plot_ownershipStatus[i]}" "${plot_plantStatus[i]}" "${plot_growth[i]}" "${plot_lastWatered[i]}"
        done
    } > "$tmp"

    mv "$tmp" "$SAVE_FILE"
}

load_garden() {
    local line key value tag id territory row column ownershipStatus plantStatus growth lastWatered

    currentTerritory=1

    plot_territory=()
    plot_row=()
    plot_column=()
    plot_ownershipStatus=()
    plot_plantStatus=()
    plot_growth=()
    plot_lastWatered=()

    while IFS= read -r line; do
        if [[ "$line" == plot\|* ]]; then
            IFS='|' read -r tag id territory row column ownershipStatus plantStatus growth lastWatered <<< "$line"
            plot_territory[id]="$territory"
            plot_row[id]="$row"
            plot_column[id]="$column"
            plot_ownershipStatus[id]="$ownershipStatus"
            plot_plantStatus[id]="$plantStatus"
            plot_growth[id]="$growth"
            plot_lastWatered[id]="$lastWatered"
        else
            IFS='=' read -r key value <<< "$line"
            case "$key" in
                version)  version="$value" ;;
                game_time) game_time="$value" ;;
                real_time) real_time="$value" ;;
                mode)  mode="$value" ;;
                
                seeds_sunflower)  seeds_sunflower="$value" ;;
                seeds_rose)  seeds_rose="$value" ;;
                seeds_cactus)  seeds_cactus="$value" ;;
                seeds_aloe)  seeds_aloe="$value" ;;
                seeds_palm)  seeds_palm="$value" ;;
                
                harvested_youngSunflower)  harvested_youngSunflower="$value" ;;
                harvested_youngRose)  harvested_youngRose="$value" ;;
                harvested_youngCactus)  harvested_youngCactus="$value" ;;
                harvested_youngAloe)  harvested_youngAloe="$value" ;;
                harvested_youngPalm)  harvested_youngPalm="$value" ;;

                harvested_grownSunflower)  harvested_grownSunflower="$value" ;;
                harvested_grownRose)  harvested_grownRose="$value" ;;
                harvested_grownCactus)  harvested_grownCactus="$value" ;;
                harvested_grownAloe)  harvested_grownAloe="$value" ;;
                harvested_grownPalm)  harvested_grownPalm="$value" ;;
                
                harvested_cactusFlowers)  harvested_cactusFlowers="$value" ;;
                harvested_partRose)  harvested_partRose="$value" ;;
                harvested_partAloe)  harvested_partAloe="$value" ;;
                harvested_coconuts)  harvested_coconuts="$value" ;;
                harvested_palmCoconuts)  harvested_palmCoconuts="$value" ;;

                water)  water="$value" ;;
                territories)  territories="$value" ;;
                coins)  coins="$value" ;;
            esac
        fi 
    done < "$SAVE_FILE"
}