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
# commits); the deploy triggered by the FIRST part used to build a corrupt
# mixed pck (new chunks 00-04 + old chunks 05-09) and publish it, breaking
# the live game until the second deploy finished. v0.6.4 (item 49) makes the
# build FAIL LOUD instead (see the verification below): a part-1 deploy now
# exits non-zero and publishes nothing, and the part-2 deploy (which has all
# the new chunks) succeeds. So after a two-part push the live site is never
# broken — the worst case is that the old version stays live until the
# second deploy finishes. Still verify index.pck's size/sha256 on the live
# site before calling a version live.
# NOTE 2: a single push of all files fails with MCP HTTP 413
# "request body too large" — the request-body limit is below the 16 MB
# snapshot limit, so a multi-part split is required. Do not try to push
# index.html + all pck chunks in one call again. v0.6.4's pck is ~15.5 MB
# (16 chunks); the first 4-part plan failed because part 1 (index.html +
# sha256 + 4 chunks, 5,338,857 B) hit the 413 limit, while v0.6.2's part 1
# (5,090,176 B) had worked — so the request-body limit is between
# 5,090,176 B and 5,338,857 B (likely 5 MiB). v0.6.4 was therefore pushed
# in 6 parts of 3 chunks (~4.0 MB each). Keep each push-files call at or
# below ~4 MB; if the pck grows, split into more parts, not bigger ones.
# (This comment also re-triggers the deploy after the v0.6.4 six-part
# push, whose final deploy had not gone live ~15 min after part F.)
cat index.pck.b64q.* | base64 -d > dist/index.pck
base64 -d index.icon.png.b64 > dist/index.icon.png
base64 -d index.png.b64 > dist/index.png
base64 -d index.apple-touch-icon.png.b64 > dist/index.apple-touch-icon.png
# --- v0.6.4 (item 49): FAIL LOUD on a mixed / truncated pck. ---
# Verify the reassembled index.pck against index.html's fileSizes
# (byte size, always) and against index.pck.sha256 when that manifest
# is present (sha256, stronger). The manifest is a text file pushed in
# part 1 alongside index.html + the first pck chunks, with content:
#   <sha256>  index.pck
# (the sha256 of the built pck, as printed by `sha256sum index.pck`).
# If either check fails, the chunks are mixed (part 1 + old part 2)
# or truncated — print an error and exit 1, so this deploy FAILS and
# publishes nothing, instead of putting a corrupt game live. The
# part-2 deploy re-runs the build with all the new chunks and passes.
EXPECTED_PCK_SIZE=$(grep -o '"index.pck":[0-9]*' index.html | grep -oE '[0-9]+')
ACTUAL_PCK_SIZE=$(stat -c%s dist/index.pck)
if [ "$ACTUAL_PCK_SIZE" != "$EXPECTED_PCK_SIZE" ]; then
  echo "ERROR: reassembled index.pck is $ACTUAL_PCK_SIZE bytes, but index.html fileSizes expects $EXPECTED_PCK_SIZE bytes — mixed or truncated chunks (two-part push not complete yet). Failing the deploy so nothing corrupt goes live." >&2
  exit 1
fi
if [ -f index.pck.sha256 ]; then
  EXPECTED_PCK_SHA=$(awk '{print $1}' index.pck.sha256)
  ACTUAL_PCK_SHA=$(sha256sum dist/index.pck | awk '{print $1}')
  if [ "$ACTUAL_PCK_SHA" != "$EXPECTED_PCK_SHA" ]; then
    echo "ERROR: reassembled index.pck sha256 $ACTUAL_PCK_SHA does not match index.pck.sha256 $EXPECTED_PCK_SHA — mixed or truncated chunks. Failing the deploy so nothing corrupt goes live." >&2
    exit 1
  fi
  echo "Verified index.pck: $ACTUAL_PCK_SIZE bytes, sha256 matches index.pck.sha256."
else
  echo "Verified index.pck: $ACTUAL_PCK_SIZE bytes, matches index.html fileSizes (no index.pck.sha256 manifest present; size check only)."
fi
# NOTE 3 (v0.6.6): this comment re-triggers the deploy after the v0.6.6
# six-part push, whose final deploy had not gone live ~10 min after part F
# (same queued-deploy pattern as v0.6.2/v0.6.3/v0.6.4). v0.6.6 pck is
# 15,337,520 B, sha256 bad9826f18aeed34ebf98f89c4078df12309b6d1e9282d80174486fe75482026.
# NOTE 4 (v0.6.6): second trigger — the first trigger (NOTE 3, landed 19:29
# local) still had not gone live ~16 min later, and the part-F deploy was
# ~56 min old. Repo state verified correct (index.html fileSizes 15337520,
# index.pck.sha256 bad9826f..., all 16 chunks present), so this is deploy
# queue slowness, not content. Re-triggering the deploy again.
