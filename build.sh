#!/bin/bash
# Stage the static site for Vercel.
# Binaries are stored base64-encoded (GitHub's push API used here is text-only),
# so decode them back into dist/ at build time.
set -e
mkdir -p dist
cp index.html index.js index.audio.worklet.js index.audio.position.worklet.js dist/
cat index.wasm.b64p.00 index.wasm.b64p.01 index.wasm.b64p.02 index.wasm.b64p.03 index.wasm.b64p.04 index.wasm.b64p.05 index.wasm.b64p.06 | base64 -d > dist/index.wasm
base64 -d index.pck.b64 > dist/index.pck
base64 -d index.icon.png.b64 > dist/index.icon.png
base64 -d index.png.b64 > dist/index.png
base64 -d index.apple-touch-icon.png.b64 > dist/index.apple-touch-icon.png
