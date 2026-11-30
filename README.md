# GTA BEST YET — the VIctory configuration measured best on this setup

A self-contained record of the configuration that produced the best result we have measured for
GTA VI through **VIctory** (the D3D12 HLE layer): the exact launcher, the exact switch set, the
three source fixes it depends on, and the numbers.

Nothing here contains machine names, user paths or credentials; every location is a parameter.

## What it is

- `play-best-yet.ps1` — the launcher wrapper: sets the cache, the two opt-outs and the memory
  switches, optionally starts the borderless helper, then calls the layer's own launcher.
- `launcher/play-foxhound.ps1` — the layer launcher this preset rides on (Series S console
  profile, `-Fast`). It carries the `PR19_*` opt-out knobs used for bisecting the crash below.
- `settings/best-yet-switches.txt` — the switch set as the layer itself logged it for the run
  that measured the numbers in `measurements.md`. Path-valued `VICTORY_MENU_*` entries are
  replaced with placeholders; they are launcher-menu state, not rendering switches.
- `patches/` — the four changes the configuration depends on. Apply to the layer tree.
- `install-shortcut.ps1` — creates a desktop shortcut for the wrapper.
- `verify.ps1` — checks what is checkable without compiling: every `.ps1` parses, every patch
  matches the tree (`git apply --check -R`), and the shipped launcher is identical to the tree's.
  Run it against the tree you built: `.\verify.ps1 -VictoryRoot <tree>`.
- `measurements.md` — what was measured, on what hardware class, and how it was read.

## Requirements

- A VIctory tree that builds on Windows (MSVC toolchain, the repo's own build steps).
- The title, and its directory passed as `-GameDir` / `-Game`.
- A cache directory that persists between runs. First run is slow (shader translation); the
  configuration below assumes a warm cache, as measured.

## Use

```powershell
# from this folder, pointing at your own tree, game and cache
.\play-best-yet.ps1 -VictoryRoot <tree> -Game <game.exe> -CacheDir <cache> -Borderless
```

Then, in the title, the numbers panel is **F3**; with `-Fast` the world runs at the settings in
`settings/best-yet-switches.txt` rather than the layer defaults.

## The measured result

```
12.8-13.3 fps at 74-78 ms/frame in world   (best of 3 consecutive log lines)
RAM 16-17 GB private                        (from the panel and the process counters)
card 8.5 of 9.1 GB used, shared 2.5 GB      (with the windows-in-card-memory switch)
prior configuration on the same box: 3.8 fps / 260 ms, RAM 17.6 GB, 96 draws/frame dropped

measured on:  AMD Ryzen 7 2700 (8C/16T, 3.2 GHz) - 2 x 8 GB DDR4-3200 (15.9 GB) -
              NVIDIA GeForce RTX 3080 10 GB, driver 32.0.16.2140 (9,283 MB visible budget) -
              Windows 11 Pro 26200 - pagefile 28 GB fixed on another drive - Series S profile,
              release build; shader cache warm (29,378 files), pipeline book 9 files

output:       Series S console profile: the title renders 1280x720 internally and is told the
              display is 3840x2160; the window is fitted to 1450x816 and run borderless
              (the layer logs "title window fitted to the screen width=1920 height=1080 to=(1450, 816)")
```

The machine matters to the result as much as the switches: 16 GB of RAM is why
`WINDOWS_BAR_MB` (RAM for VRAM) is worth 2-3 GB here, a 10 GB card is why it fits, and the
Zen+ CPU is why frame preparation dominates (62-67 of 75-85 ms) instead of the GPU.

Details, including why `WINDOWS_BAR_MB` matters and what was refused, are in `measurements.md`.

## The three fixes in `patches/`

1. `0001-menu-status-line-box.patch` — **the crash fix.** The launcher HUD's status line copied a
   box the width of the text line into a source texture the size of the whole canvas; a long line
   (808 px) overran a 736 px canvas and D3D12 refused the entire command list with
   `0x80070057`, which the layer reports as `host GPU failure`. Every configuration crashed in
   6-21 s before this; nothing after it.
2. `0002-copy-box-clamp.patch` — a defensive clamp on the title's copy boxes in `list.rs`, plus a
   one-time warning naming the two textures when the box had to be clamped.
3. `0003-close-failure-names-its-commands.patch` — with DRED on, a list that fails to close now
   prints the commands it holds, so the next such failure names itself instead of needing
   bisection.
4. `0004-hud-stacked.patch` — the numbers panel and the layer's status line are drawn at the same
   corner and overwrote each other; the line is drawn under the panel and both follow F3.

## Not included

- No shader/pipeline caches (build them: `victory shaders <game folder>`, then `victory warm --used`
  after one recorded run).
- No game files, no layer binaries, no tokens.
- No tuning for any other GPU or RAM size: the memory result is from a 16 GB machine with a
  ~9.1 GB visible-VRAM AMD card, and the window switch trades RAM for VRAM.
