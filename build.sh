#!/bin/bash
# Stage the static site for GitHub Pages.
# Binaries are stored base64-encoded (GitHub's push API used here is text-only),
# so decode them back into dist/ at build time.
set -e
mkdir -p dist
cp index.html index.js index.audio.worklet.js index.audio.position.worklet.js dist/
cat index.wasm.b64q.00 index.wasm.b64q.01 index.wasm.b64q.02 index.wasm.b64q.03 index.wasm.b64q.04 index.wasm.b64q.05 index.wasm.b64q.06 index.wasm.b64q.07 index.wasm.b64q.08 index.wasm.b64q.09 index.wasm.b64q.10 index.wasm.b64q.11 index.wasm.b64q.12 | base64 -d > dist/index.wasm
cat index.pck.b64q.00 index.pck.b64q.01 index.pck.b64q.02 index.pck.b64q.03 index.pck.b64q.04 | base64 -d > dist/index.pck
base64 -d index.icon.png.b64 > dist/index.icon.png
base64 -d index.png.b64 > dist/index.png
base64 -d index.apple-touch-icon.png.b64 > dist/index.apple-touch-icon.png
