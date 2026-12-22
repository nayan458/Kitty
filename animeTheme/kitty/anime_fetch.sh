#!/usr/bin/env zsh
# Shows fastfetch system info alongside a random anime image from
# ~/Pictures/TerminalAnime, kitty-icat style (see screenshot in chat history).

IMAGE_DIR="$HOME/Pictures/TerminalAnime"

# Only run inside kitty, and only for interactive shells.
if [[ "$TERM" == xterm-kitty ]] && [[ -o interactive ]]; then
    # Let kitty finish resizing to the remembered window size before we
    # draw anything, otherwise the resize repaint wipes our output.
    sleep 0.3

    if [[ -d "$IMAGE_DIR" ]]; then
        images=("$IMAGE_DIR"/*.(png|jpg|jpeg|gif|webp)(N))
    fi

    fastfetch

    if (( ${#images[@]} > 0 )); then
        pick=$images[$(( RANDOM % ${#images[@]} + 1 ))]
        cols=$(tput cols)
        lines=$(tput lines)
        img_w=$(( cols / 2 ))
        kitty +kitten icat --align right --place "${img_w}x${lines}@$((cols - img_w))x0" "$pick"
    fi
fi
