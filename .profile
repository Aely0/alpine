if [ -t 1 ] && [ "$SHELL" != "/usr/bin/fish" ]; then
    exec /usr/bin/fish
fi
