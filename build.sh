#!/bin/sh
# SPDX-License-Identifier: MPL-2.0
# Copyright (C) 2026 Charles Vestal
# Build CTL-1 with fm1-base (base/, a git submodule; see BUILDING.md).
#   ./build.sh [--release X.Y] [--no-ble] [--host | --web]
#   JIELI_TOOLCHAIN  JieLi Linux toolchain (default: ~/.jieli/toolchain)
#   AC79_SDK         JieLi AC79 SDK checkout (default: ~/fw-AC79_AIoT_SDK)
#   PYTHON           a Python with Pillow (and libraqm, for the fonts)
set -e
cd "$(dirname "$0")"

cleanup() {
    git -C base checkout -- device/main_fm1.c tools/gen_font.py 2>/dev/null || true
    rm -f base/assets/fonts/ReadexPro-SemiBold.ttf
}
trap cleanup EXIT INT TERM

if [ -f app/main_fm1.c ]; then
    cp app/main_fm1.c base/device/main_fm1.c
fi

if [ -f app/gen_font.py ]; then
    cp app/gen_font.py base/tools/gen_font.py
fi

if [ -f app/ReadexPro-SemiBold.ttf ]; then
    cp app/ReadexPro-SemiBold.ttf base/assets/fonts/ReadexPro-SemiBold.ttf
fi

export JIELI_TOOLCHAIN="${JIELI_TOOLCHAIN:-$HOME/.jieli/toolchain}"
export AC79_SDK="${AC79_SDK:-$HOME/fw-AC79_AIoT_SDK}"
PY="${PYTHON:-python3}"
[ -f base/tools/build.py ] || { echo "build.sh: no fm1-base in base/ (git submodule update --init --recursive)"; exit 1; }
"$PY" -c 'import PIL' 2>/dev/null || { echo "build.sh: $PY has no Pillow (pip3 install Pillow)"; exit 1; }
"$PY" base/tools/build.py app "$@"
status=$?
exit $status
