#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
case "${1:-}" in
    steady|backpressure) ;;
    *) exit 2 ;;
esac
mkdir -p out
iverilog -g2005 -s feature_endpoint_tb -o out/endpoint.vvp lab/endpoint.v
vvp out/endpoint.vvp "+$1"
