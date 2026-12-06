# Ashes — web build

Playable Godot 4.5 web export of Ashes, the micro metroidvania. Every push to
`main` auto-deploys to Vercel, so the live link always serves the latest
version here.

## Layout

- `index.html`, `index.js`, `index.audio.*.js` — the Godot web shell (plain text).
- `index.wasm.b64q.00`–`.12`, `index.pck.b64`, `*.png.b64` — the game binary
  (`index.wasm`, `index.pck`) and icons, stored base64-encoded and split into
  4 MB text chunks, because the upload path used to push them only accepts
  text files and rejects requests bigger than a few MB.
- `build.sh` + `vercel.json` — Vercel runs `bash build.sh`, which decodes the
  binaries into `dist/` and serves that folder.

## Updating

Re-export the Godot web build, re-encode the binaries, and push all files to
`main`. Vercel rebuilds automatically — no claiming, no new link.
