DAY=86400

plant_info() {
regen=0
sellPartial=0
sellFlowered=0
coconutsI=0
coconutsII=0
coconut=0
palmCoconut=0
flowerAfter=0
    case "$1" in
        sunflower)
            plantName="Sunflower"
            toYoung=$((1 * DAY))
            toGrown=$((2 * DAY))
            waterEvery=$((1 * DAY))
            droplets=1
            wiltAfter=$((1 * DAY))
            dieAfter=$((2 * DAY))

            seedPrice=10
            sellYoung=15
            sellGrown=20
            ;;
        rose)
            plantName="Rose"
            toYoung=$((2 * DAY))
            toGrown=$((3 * DAY))
            regen=$((3 * DAY))
            waterEvery=$((2 * DAY))
            droplets=2
            wiltAfter=$((1 * DAY))
            dieAfter=$((3 * DAY))

            seedPrice=20
            sellYoung=30
            sellGrown=40
            sellPartial=20
            ;;
        cactus)
            plantName="Cactus"
            toYoung=$((4 * DAY))
            toGrown=$((5 * DAY))
            flowerAfter=$((3 * DAY))
            waterEvery=$((7 * DAY))
            droplets=1
            wiltAfter=$((7 * DAY))
            dieAfter=$((14 * DAY))

            seedPrice=30
            sellYoung=45
            sellGrown=60
            sellFlowered=75
            ;;
        aloe)
            plantName="Aloe"
            toYoung=$((5 * DAY))
            toGrown=$((7 * DAY))
            regen=$((7 * DAY))
            waterEvery=$((6 * DAY))
            droplets=1
            wiltAfter=$((5 * DAY))
            dieAfter=$((10 * DAY))

            seedPrice=40
            sellYoung=60
            sellGrown=80
            sellPartial=60
            ;;
        palm)
            plantName="Palm"
            toYoung=$((6 * DAY))
            toGrown=$((10 * DAY))
            coconutsI=$((7 * DAY))
            coconutsII=$((5 * DAY))
            waterEvery=$((2 * DAY))
            droplets=2
            wiltAfter=$((2 * DAY))
            dieAfter=$((4 * DAY))

            seedPrice=60
            sellYoung=90
            sellGrown=120
            coconut=30
            palmCoconut=270
            ;;
    esac
}

plant_stage() {
    local i="$1" grownAt

    if [ "${plot_plantStatus[i]}" = "empty" ]; then
        stage="empty"
        return
    else
        plant_info "${plot_plantStatus[i]}"
    fi

    grownAt=$(("$toYoung" + "$toGrown"))

    if ((plot_growth[i] < toYoung)); then
        stage="sprout"
    elif ((plot_growth[i] < grownAt)); then
        stage="young"
    else
        stage="grown"
        if ((flowerAfter > 0 && plot_growth[i] >= grownAt + flowerAfter)); then
            stage="flowers"
        fi
        if ((coconutsI > 0 && plot_growth[i] >= grownAt + coconutsI)); then
            stage="coconuts"
        fi
    fi
}

plant_health() {
    local i="$1" sinceWatered

    if [ "${plot_plantStatus[i]}" = "empty" ]; then
        health="none"
        return
    else
        plant_info "${plot_plantStatus[i]}"
    fi

    sinceWatered=$(("$game_time" - plot_lastWatered[i]))

    if ((sinceWatered < waterEvery)); then
        health="healthy"
    elif ((sinceWatered < waterEvery + wiltAfter)); then
        health="thirsty"
    elif ((sinceWatered < waterEvery + dieAfter)); then
        health="wilted"
    else
        health="dead"
    fi
}

update_plants() {
    local oldTime="$1"
    local i wiltAt endAt added maxGrowth

    for (( i=0; i<${#plot_plantStatus[@]}; i++ )); do
        [ "${plot_plantStatus[i]}" = "empty" ] && continue

        plant_info "${plot_plantStatus[i]}"

        wiltAt=$((plot_lastWatered[i] + waterEvery + wiltAfter))

        if ((game_time < wiltAt)); then
            endAt=$game_time
        else
            endAt=$wiltAt
        fi

        added=$((endAt - oldTime))
        if ((added < 0)); then
            added=0
        fi

        plot_growth[i]=$((plot_growth[i] + added))

        maxGrowth=$((toYoung + toGrown + flowerAfter + coconutsI))
        if ((plot_growth[i] > maxGrowth)); then
            plot_growth[i]=$maxGrowth
        fi
    done
}