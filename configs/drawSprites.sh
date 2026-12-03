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

# scale info: 1 is normal, 2 makes it double size. no problem tho, we all know size doesn't matter...