---
name: sao-theme-media
description: |
  Rebuild the SAO Theme MiniMax Code plugin's media from source: the three 4K boot battle
  scenes, the game-client login clip, and the three wallpapers (static 4K, video, animated
  WebP). Use when the user asks to "dựng lại media", "rebuild the boot scenes", "re-encode
  the wallpaper", "regenerate the SAO theme assets", or reports that a scene or wallpaper
  looks wrong, blurry, or oversized. Covers the exact ffmpeg / Real-ESRGAN commands that
  reproduce the shipped files byte-for-byte, the package size limits, and the install +
  verify steps. Do NOT use for editing the boot page HTML/CSS/JS behaviour, for theme colour
  tokens, or for one-off ffmpeg jobs unrelated to this plugin.
---

# SAO Theme — Rebuild the media

Reproduce the shipped media of the `sao-theme` plugin from the media already committed under
`_sources/`. Every command below was verified by rebuilding the artifact and comparing
SHA-256 against the file that ships; the hashes matched exactly.

Repo root: the folder containing `pages/`, `wallpapers/`, `appearance/`, `_sources/`.
This skill ships inside the `sao-theme` plugin, so in a session that has the plugin enabled it
is listed as `sao-theme:sao-theme-media` — load it with that namespaced name. Reading this file
directly from the repo works just as well and is the fallback when the plugin is not installed.
All scripts live in `_sources/build2/` and resolve their own paths, so run them from any
working directory.

## Inputs to collect

- Which artifact changed. The pipeline is split so a single stage can be rerun without touching
  the others: boot scenes, login clip, wallpapers.
- Whether Real-ESRGAN is available. It **is** committed under `_sources/build2/tools/realesrgan/`
  (binary + models, 94 MB, BSD-3-Clause with its `LICENSE` alongside), so a fresh clone can run
  the upscale stage with no download. If that folder is empty, restore it with
  `git sparse-checkout set "/*"` before starting.
- If the user wants the output identical to the shipped files, compare hashes rather than
  eyeballing frames — the encode settings are already correct, so any difference is a bug.

## Setup

Real-ESRGAN ncnn-vulkan, release **20220424**, is committed at
`_sources/build2/tools/realesrgan/` so that `realesrgan-ncnn-vulkan.exe` sits there and the
models live in `_sources/build2/tools/realesrgan/models/`. Nothing to install. It is
BSD-3-Clause (upstream `xinntao/Real-ESRGAN`); the licence text ships in the same folder, so
keep it if you move the binary. If the folder is missing, either
`git sparse-checkout set "/*"` or download
`https://github.com/xinntao/Real-ESRGAN-ncnn-vulkan/releases/download/20220424/realesrgan-ncnn-vulkan-20220424-windows.zip`
and unzip it there.

A fresh clone has this folder on disk normally. On the machine that authored the repo it is
excluded from the working tree with `git sparse-checkout` to save disk, and that exclusion is
local config — it does not travel with the clone. If the folder is missing there,
`git sparse-checkout set "/*"` restores it; `git checkout` alone does nothing while the
exclusion is active.

Prerequisites: `ffmpeg` and `ffprobe` on PATH, Node.js for the verify scripts, PowerShell 5.1
(the scripts are PowerShell and use no PowerShell 7 syntax).

## Procedure

### 1. Boot battle scenes (three clips)

The three scenes are GIFs that must be cropped, upscaled twice, then encoded. One pass of
Real-ESRGAN is not enough: measured Laplacian variance on a 900×900 crop of the same frame
sequence gave 16.6 for Lanczos-only versus 134.9 for two passes — roughly 8× sharper.

```powershell
cd "<repo>"
powershell -NoProfile -ExecutionPolicy Bypass -File .\_sources\build2\extract-frames.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\_sources\build2\upscale-frames.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\_sources\build2\encode.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\_sources\build2\s3final.ps1
```

Why this order: `extract-frames.ps1` writes `in1/` `in2/` `in3/` (24 / 58 / 26 frames) with
the watermark strip cropped off the top of clips 1 and 3; `upscale-frames.ps1` produces
`p1_*/` (×4) then `p2_*/` (×2); `encode.ps1` turns `p2_*` into the 4K and 1080p MP4s plus
posters; `s3final.ps1` re-encodes scene 3 with its grade because that scene needs a speed-up
and extra sharpening that the shared encoder does not apply.

Partial rebuilds: `encode.ps1` rewrites scene 1, 2 **and** 3, and `s3final.ps1` must run
after it to put scene 3 back into its graded form. If only one scene must change, still run
the pair `encode.ps1` → `s3final.ps1` and verify all three scenes' hashes afterwards, because
skipping `encode.ps1` leaves scene 3 ungraded.

Scene 3 needs its own treatment: the source GIF is 500×281 and already motion-blurred, and no
higher-resolution variant exists. Its grade (`unsharp=5:5:0.70` + `unsharp=13:13:0.50` +
`eq=contrast=1.12:saturation=1.20:gamma=0.98` + `setpts=0.73*PTS`, turning 2.6s into 1.8s)
is what makes the blur read as speed lines. Two unsharp passes beat one: measured Laplacian
variance on the 1080p output went from 1695 to 2566 (×1.51) when the single `unsharp=7:7:0.75`
pass was replaced by the 5×5 + 13×13 pair. `s3final.ps1` also writes the poster at 1920×1080
so it matches scenes 1 and 2. Running `encode.ps1` alone leaves scene 3 looking soft; run
`s3final.ps1` after it.

Frame-rate mapping, because it is not obvious from the files: clip 1 is `100/7` fps (24 frames
over 1.68s), clip 2 is `100/4` (58 frames over 2.32s), clip 3 is `100/10` (26 frames over
2.6s). `encode.ps1` already encodes these.

### 2. Login clip

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\_sources\build2\build-login.ps1
```

The crop is `crop=1140:1080:748:0`. The source frame holds three characters — Alice, Kirito,
Asuna — and x=748 is the position that drops Alice while keeping Kirito's shoulder and both
raised arms with the crossed sword. x=746 and x=750 land on visibly different framing (PSNR
against the shipped frame drops from ~40 dB to ~22 dB), so do not "adjust" this number.

The clip must not reuse the wallpaper art; the user rejected a duplicate image on the login
screen.

### 3. Wallpapers

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\_sources\build2\build-wallpaper.ps1
```

This writes the static 4K wallpaper (Real-ESRGAN `realesrgan-x4plus-anime -s 4` → 7680×4320 →
Lanczos 3840×2160 + `unsharp=5:5:0.25`), the video wallpaper (stream copy of
`_sources/wallpaper-aincrad.mp4` with `+faststart`), its poster, and the animated WebP
(`libwebp_anim`, quality 46, 12 fps, infinite loop).

The video wallpaper is deliberately **not** AI-upscaled: it is the original 1080p60 artwork and
upscaling it would soften the line art. The static 4K is the opposite case — it comes from a
1920×1080 still that does need upscaling.

### 4. Install and verify

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\_sources\build2\verify-package.ps1
```

`verify-package.ps1` checks the boot script parses, both JSON files are valid and BOM-free,
and reports `PKG_DIFF=0` meaning the installed plugin matches the repo byte for byte. A
non-zero diff means the install did not land — rerun `install.ps1`.

Installing does not apply anything. Give the user `minimax://plugin/details?name=sao-theme`
to pick the theme, wallpaper, and startup screen, then restart MiniMax Code.

## Output contract

- Changed media files under `pages/boot/` and `wallpapers/`.
- `verify-package.ps1` output showing `NODE_CHECK_OK`, `JSON_OK`, and `PKG_DIFF=0`.
- The install link for the user to apply the theme themselves.

## Failure handling

- **A single file exceeds 16 MiB.** `encode.ps1` already raises CRF until the file fits under
  15.5 MB. If it still does not fit, the scene is too long — shorten it rather than pushing CRF
  past 23, because CRF 17 on scene 2 produced 28.4 MB and still looked soft.
- **Real-ESRGAN reports "unknown model dir type".** `-m` is the *model directory* and `-n` is
  the *model name*: `-m models -n realesr-animevideov3`. Passing a model name to `-m` is the
  usual mistake.
- **"inputpath and outputpath must be either file or directory at the same time".** When the
  input is a single file, the output must also be a single file. Passing a directory as output
  for a file input fails; this is why `build-wallpaper.ps1` writes a PNG file, not a folder.
- **Real-ESRGAN is missing.** Only the upscale stages need it. The login clip and the video /
  WebP / poster wallpapers rebuild without it; the static 4K wallpaper and the boot scenes do
  not. Restore it with `git sparse-checkout set "/*"`.
- **Sharpening the 500px source before the upscale.** This raises the measured sharpness
  the most (Laplacian variance 3624 against 2566) but the upscale then invents background
  texture — visible as crunchy noise instead of detail. It is over-processing; keep the grade
  in `s3final.ps1` instead.
- **Deleting an intermediate cache is blocked.** The host rejects `Remove-Item -Recurse`
  and similar permanent-delete commands. Rename the folder instead (for example `p1_3` →
  `p1_3_old`): `upscale-frames.ps1` then sees a missing output and re-runs that stage, and the
  old data stays recoverable.
- **Rebuilt files differ from the shipped ones.** Do not accept "close enough". Compare
  `git hash-object <file>` against `git rev-parse HEAD:<file>` for binary files — redirecting
  binary output with `>` in PowerShell 5.1 corrupts it and produces a false mismatch.

## Examples

Input: "cảnh 3 trong màn khởi động bị mờ, dựng lại đi"
Output: rerun `s3final.ps1`, confirm `scene-3-4k.mp4` and `scene-3-1080p.mp4` hashes match
the committed versions, then reinstall and verify.

Input: "nền mới bị nén lại thành ảnh tĩnh trên máy tắt animation"
Output: this is not a media bug — the app only renders `<video>` wallpapers when
`reducedMotion` is false, and the animated WebP wallpaper is the variant that still moves on
such a machine. See the wallpaper notes in `AGENTS.md`.
