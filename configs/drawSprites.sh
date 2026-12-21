RESET=$'\e[0m'

sprite() {
    local grid="$1"
    local colors="$2"
    local scale="${3:-1}"
    local row out i s block rgb

    while read -r key rgb _; do
        [ -n "$key" ] && printf -v "C_$key" '%s' "$rgb"
    done <<< "$colors"

    block=""
    for (( s=0; s<scale; s++ )); do block+="  "; done

    while IFS= read -r row; do
        out=""
        for (( i=0; i<${#row}; i++ )); do
            key=${row:i:1}
            if [ "$key" = "." ]; then
                out+="${RESET}${block}"
            else
                name="C_$key"
                out+=$'\e[48;2;'"${!name}"'m'"$block"
            fi
        done
        for (( s=0; s<scale; s++ )); do
            printf '%s%s\n' "$out" "$RESET"
        done
    done <<< "$grid"
}

sprite_at() {
    local row="$1"
    local col="$2"
    local grid="$3"
    local colors="$4"
    local line out i key rgb name

    while read -r key rgb _; do
        [ -n "$key" ] && printf -v "C_$key" '%s' "$rgb"
    done <<< "$colors"

    while IFS= read -r line; do
        out=$'\e['"$row;$col"'H'
        for (( i=0; i<${#line}; i++ )); do
            key=${line:i:1}
            if [ "$key" = "." ]; then
                out+=$'\e[2C'
            else
                name="C_$key"
                out+=$'\e[48;2;'"${!name}"'m  '
            fi
        done
        printf '%s%s' "$out" "$RESET"
        row=$((row + 1))
    done <<< "$grid"
}

grid_height() {
    local line count=0
    while IFS= read -r line; do
        count=$((count + 1))
    done <<< "$1"
    height=$count
}

# scale info: 1 is normal, 2 makes it double size. no problem tho, we all know size doesn't matter...