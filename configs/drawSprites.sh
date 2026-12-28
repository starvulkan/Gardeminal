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

canvas_clear() {
    canvasW="$1"
    canvasH="$2"
    canvas=()
}

canvas_add() {
    local grid="$1" colors="$2" y="$3"
    local line x key rgb name

    while read -r key rgb _; do
        [ -n "$key" ] && printf -v "C_$key" '%s' "$rgb"
    done <<< "$colors"

    while IFS= read -r line; do
        for (( x=0; x<${#line}; x++ )); do
            key=${line:x:1}
            [ "$key" = "." ] && continue
            name="C_$key"
            canvas[y * canvasW + x]="${!name}"
        done
        y=$((y + 1))
    done <<< "$grid"
}

canvas_draw() {
    local row="$1" col="$2"
    local x y out top bottom

    for (( y=0; y<canvasH; y+=2 )); do
        out=$'\e['"$row;$col"'H'
        for (( x=0; x<canvasW; x++ )); do
            top="${canvas[y * canvasW + x]:-}"
            bottom="${canvas[(y + 1) * canvasW + x]:-}"

            if [ -n "$top" ] && [ -n "$bottom" ]; then
                out+=$'\e[38;2;'"$top"';48;2;'"$bottom"'m▀'
            elif [ -n "$top" ]; then
                out+="$RESET"$'\e[38;2;'"$top"'m▀'
            elif [ -n "$bottom" ]; then
                out+="$RESET"$'\e[38;2;'"$bottom"'m▄'
            else
                out+="$RESET "
            fi
        done
        printf '%s%s' "$out" "$RESET"
        row=$((row + 1))
    done
}

sprite_at() {
    local row="$1" col="$2" grid="$3" colors="$4"
    local firstLine="${grid%%$'\n'*}"

    grid_height "$grid"
    canvas_clear "${#firstLine}" "$height"
    canvas_add "$grid" "$colors" 0
    canvas_draw "$row" "$col"
}

grid_height() {
    local line count=0
    while IFS= read -r line; do
        count=$((count + 1))
    done <<< "$1"
    height=$count
}

# scale info: 1 is normal, 2 makes it double size. no problem tho, we all know size doesn't matter...