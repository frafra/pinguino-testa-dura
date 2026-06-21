#!/usr/bin/env bash

set -eux

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
FCOS_DIR="$SCRIPT_DIR/../infra/fcos"
OUTPUT="$FCOS_DIR/fedora-coreos-custom.iso"

rm -f "$OUTPUT"
exec coreos-installer iso ignition embed \
    -i <(butane "$FCOS_DIR/custom.bu") \
    -o "$OUTPUT" \
    "$FCOS_DIR/fedora-coreos.iso"