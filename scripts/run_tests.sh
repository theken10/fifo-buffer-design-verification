#!/usr/bin/env sh
set -eu
ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"
mkdir -p "$BUILD_DIR"
command -v iverilog >/dev/null 2>&1 || { echo "ERROR: install Icarus Verilog (iverilog)." >&2; exit 127; }
command -v vvp >/dev/null 2>&1 || { echo "ERROR: install vvp (Icarus Verilog)." >&2; exit 127; }
iverilog -g2012 -Wall -s tb_fifo_sync -o "$BUILD_DIR/tb_fifo_sync.vvp" \
  "$ROOT_DIR/rtl/fifo_sync.sv" "$ROOT_DIR/tb/tb_fifo_sync.sv"
(cd "$BUILD_DIR" && vvp tb_fifo_sync.vvp)
