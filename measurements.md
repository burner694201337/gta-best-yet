# GTA BEST YET â€” measurements

All figures are from the layer's own per-30-second log lines and from the numbers panel, on one
machine: an AMD Ryzen 7 2700 (8C/16T), 16 GB DDR4-3200, an NVIDIA RTX 3080, 9.1 GB usable of 10 GB, Windows 11,
Series S console profile, release build. "In world" means after the title's opening, with the
frame cap not binding (33.3 ms lines are the menu cap and are excluded).

## The result

```
12.8 fps / 78.0 ms      in world, steady
13.3 fps / 75.0 ms      in world, best consecutive line
 1.8 fps / 547.6 ms     one streaming stall (copies 25.4 ms, 62.6 MB up, 21.7 MB back)
                        frame composition at that moment: 67.1 ms preparing
                        (copies 30.1 ms / 66.4 MB, textures 2.4 ms / 22.0 MB),
                        0.0 ms on the GPU, 18.6-21.3 ms copying back
```

Memory in the same configuration, read from the process and the panel rather than the log
(the release log carries no memory line; only diagnostics builds print `MB private`):

```
RAM private 16-17 GB         (18.9 GB without the window switch)
shared with card 2.5 GB      (5.6 GB without it)
card in use 8.5 of 9.1 GB
```

## What it replaced, same box, same content

```
before: 3.8 fps / 260 ms, RAM 17.6 GB, "DRAWS 67 DROPPED 96", panel read
        "nothing of ours queued 259.4 ms (the card about 2% busy)"
```

## The path, with the numbers that moved it

| change | measured effect |
|---|---|
| shader cache warm (29,378 shaders) + pipeline book | first frames stop compiling: 7.2 fps / 138 ms cold vs 19.5 fps / 51.2 ms warm on the same content |
| `WINDOWS_BAR_MB=4096` + `CARD_BUFFERS_MB=1536` | RAM 18.9 â†’ 16.1 GB, shared 5.6 â†’ 2.5 GB, card 8.5 of 9.1 GB |
| `-Fast` without pipelines-from-pieces | 945 pixel-stage shaders never translate, so the draws that need them are not attempted |
| menu status-line box clamp | crash rate: every run in 6-21 s â†’ zero over 22.5 minutes and 274 logged fps lines |
| HUD stacking | panel (FPS/RAM/VRAM) and status line (SHADERS/STORAGE) visible together instead of overwriting each other |

## Comparison with a low-VRAM fork, same box, same content

A fork built for 8-12 GB cards, with its own preset (texture pooling in 16 MiB blocks, 1 GB
card-side copies, THIN off), shader cache prewarmed to 25,779 shaders:

```
median 11.3 fps / 88.4 ms over 238 uncapped lines (min 0.3, max 28.6; 36 menu-capped)
RAM private 18.94 GB, shared 4.89 GB, card 8.15 GB   -> "more RAM, less fps" than this config
393-455 draws/frame dropped for missing host pipelines while its book was still filling
```

That fork's own report credits texture pooling with 2.5-3x in streaming (2.4-3.1 â†’ 6.0-10.8 fps
during streaming, 10.1-17.8 steady), which is the part worth borrowing rather than its switch set.

## Method notes

- Count only log lines with a real frame time; the 30.0 fps / 33.3 ms lines are the menu cap.
- Use medians, not means: one 3.4 fps / 291 ms stall moves a mean by more than a whole fps.
- Read memory from the process (`PrivateMemorySize64`, `WorkingSet64`) and from
  `\GPU Adapter Memory(*)\Dedicated Usage` / `Shared Usage`; the release log does not carry it.
- Screenshots: PrintWindow on the title's window; CopyFromScreen fails when the desktop session is
  disconnected ("The handle is invalid"), and PrintWindow blocks on a dead window handle, so
  validate the handle (`IsWindow`) before each capture and key the capture folder on the process id.
