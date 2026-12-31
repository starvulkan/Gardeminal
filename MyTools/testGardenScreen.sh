# the following amazing script tests the rendering of the garden!

cd "$(dirname "$0")"
source ../configs/drawSprites.sh
source ../graphicsASCII/spriteColors.sh
source ../graphicsASCII/spritePixelASCII.sh
source ../configs/save_system.sh
source ../configs/gameClock.sh
source ../configs/plantLogic.sh
source ../configs/gardenScreen.sh
source ../configs/gardenActions.sh
source ../configs/storeScreen.sh
source ../graphicsASCII/textLOGOPixel.sh
source ../configs/sellScreen.sh

D=86400

new_garden
game_time=$((10 * D + 14 * 3600 + 30 * 60))
coins=350; mode="fast"; water=12
seeds_sunflower=3; seeds_rose=1; seeds_palm=2

setup_plot() {
    plot_ownershipStatus[$1]="owned"
    plot_plantStatus[$1]="$2"
    plot_growth[$1]=$(($3 * D))
    plot_lastWatered[$1]=$((game_time - $4 * D))
}

setup_plot 0 empty 0 0
setup_plot 1 sunflower 0 0
setup_plot 2 sunflower 2 0
setup_plot 3 rose 5 2
setup_plot 4 cactus 12 0
setup_plot 5 aloe 12 0
setup_plot 6 palm 23 0
setup_plot 7 palm 8 0
setup_plot 8 sunflower 2 2
setup_plot 9 rose 3 9

tput civis
clear
draw_garden
draw_corners

currentPlot=0
draw_frame "$currentPlot" "$FRAME_ON"

while read_key; do
    case "$key" in
        quit)  break ;;
        select)  plot_action ;;
        harvest)  harvest_plot ;;
        skip)  skip_time ;;
        store)  open_store ;;
        *)  show_message ""
        move_garden "$key" ;;
    esac
done

tput cnorm
clear