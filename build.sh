#!/bin/bash
# Stage the static site for GitHub Pages.
# Binaries are stored base64-encoded (GitHub's push API used here is text-only),
# so decode them back into dist/ at build time.
set -e
mkdir -p dist
cp index.html index.js index.audio.worklet.js index.audio.position.worklet.js dist/
cat index.wasm.b64q.00 index.wasm.b64q.01 index.wasm.b64q.02 index.wasm.b64q.03 index.wasm.b64q.04 index.wasm.b64q.05 index.wasm.b64q.06 index.wasm.b64q.07 index.wasm.b64q.08 index.wasm.b64q.09 index.wasm.b64q.10 index.wasm.b64q.11 index.wasm.b64q.12 | base64 -d > dist/index.wasm
# NOTE: the pck is reassembled from ALL chunks via glob, so the chunk count
# can grow without editing this file. The pck is pushed in two parts (two
# commits); the deploy triggered by the FIRST part builds a corrupt mixed
# pck (new chunks 00-04 + old chunks 05-09), and only the deploy triggered
# by the SECOND part produces the correct file. So after a two-part push the
# live site is briefly broken until the second deploy finishes — wait for it
# and verify index.pck's size/sha256 before calling the version live.
# NOTE 2: a single push of all 11 files (8.96 MB) fails with MCP HTTP 413
# "request body too large" — the request-body limit is below the 16 MB
# snapshot limit, so the two-part split is required. Do not try to push
# index.html + all pck chunks in one call again.
cat index.pck.b64q.* | base64 -d > dist/index.pck
base64 -d index.icon.png.b64 > dist/index.icon.png
base64 -d index.png.b64 > dist/index.png
base64 -d index.apple-touch-icon.png.b64 > dist/index.apple-touch-icon.png
