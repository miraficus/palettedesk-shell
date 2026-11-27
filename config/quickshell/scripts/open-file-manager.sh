#!/usr/bin/env bash

if command -v dolphin >/dev/null 2>&1; then
    exec dolphin "$@"
fi
exec thunar "$@"
