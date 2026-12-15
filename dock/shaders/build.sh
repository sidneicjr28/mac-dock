#!/bin/sh
# Rebuilds the committed .qsb files (needs qt6-shadertools). Run after editing a shader.
set -e
cd "$(dirname "$0")"
QSB=$(command -v qsb || echo /usr/lib/qt6/bin/qsb)
for f in *.frag; do "$QSB" --qt6 -o "$f.qsb" "$f"; done
