sprite() {
    local grid="$1"
    local scale="${2:-1}"
    local row out i s block rgb

    block=""
    for (( s=0; s<scale; s++ )); do block+="  "; done

    while IFS= read -r row; do
        out=""
        for (( i=0; i<${#row}; i++ )); do
            spriteColor "${row:i:1}"
            if [ -z "$rgb" ]; then
                out+="${RESET}${block}"
            else
                out+=$'\e[48;2;'"$rgb"'m'"$block"
            fi
        done
        for (( s=0; s<scale; s++ )); do
            printf '%s%s\n' "$out" "$RESET"
        done
    done <<< "$grid"
}

# scale info: 1 is normal, 2 makes it double size. no problem tho, we all know size doesn't matter...