#!/bin/bash
copy_file() {
    cp "$1" "$2" || { echo "Error: Failed to copy $1 to $2"; exit 1; }
}

if [ ! -z "$CREAM_CONFIG_PATH" ]; then
    if [ ! -f "$CREAM_CONFIG_PATH" ]; then
        echo "Error: cream_api.ini not found in CREAM_CONFIG_PATH."; exit 1;
    fi
else
    if [ ! -f "$PWD/cream_api.ini" ]; then
        echo "Error: cream_api.ini not found in the current working directory."; exit 1;
    fi
    # The shim reads CREAM_CONFIG_PATH as the path of the ini file and falls back
    # to a cwd-relative lookup, but processes started from Steam (e.g. the Paradox
    # launcher) don't have the game dir as their cwd, so always set it explicitly.
    export CREAM_CONFIG_PATH="$PWD/cream_api.ini"
fi

copy_file "$PWD/lib32Creamlinux.so" /tmp/lib32Creamlinux.so
copy_file "$PWD/lib64Creamlinux.so" /tmp/lib64Creamlinux.so

# libsteam_api.so is deliberately NOT preloaded: the game dir's copy is older than
# the one some hosts bundle (e.g. greenworks in the Paradox launcher), and by
# SONAME the preloaded copy would shadow it, breaking the host's own Steam API calls.
LD_PRELOAD="$LD_PRELOAD /tmp/lib64Creamlinux.so /tmp/lib32Creamlinux.so" "$@"
EXITCODE=$?
rm -f /tmp/lib32Creamlinux.so /tmp/lib64Creamlinux.so
exit $EXITCODE
