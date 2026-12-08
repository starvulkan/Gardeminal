update_clock() {
    local currentTime elapsedTime

    currentTime=$(date +%s)
    elapsedTime=$(("$currentTime" - "$real_time"))

    if (( elapsedTime < 0 )); then
        elapsedTime=0
    else
        :
    fi

    game_time=$(("$game_time" + "$elapsedTime"))
    real_time="$currentTime"
}

DHM() {
    gameDay=$(("$game_time" / 86400 + 1))
    gameSeconds=$(("$game_time" % 86400))
    gameHours=$(("$gameSeconds" / 3600))
    gameMinutes=$(("$gameSeconds" % 3600 / 60))
}

is_day() {
    if (( gameHours >= 6 && gameHours < 18 )); then
        sky="sun"
    else
        sky="moon"
    fi
}

skip_phase() {
    local todayStart

    if [[ "$mode" != "fast" ]]; then
        return
    fi

    DHM

    todayStart=$(("$game_time" - "$gameSeconds"))

    if (("$gameSeconds" < 21600)); then
        game_time=$(("$todayStart" + 21600))
    elif (("$gameSeconds" < 64800)); then
        game_time=$(("$todayStart" + 64800))
    else
        game_time=$(("$todayStart" + 86400 + 21600))
    fi
    
    DHM
    is_day
}