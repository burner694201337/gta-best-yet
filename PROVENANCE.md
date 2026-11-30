# Where `source/` comes from, and what it takes to rebuild

## Provenance

```
repository   https://github.com/Smoodie7/VIctory-NVIDIA          (public)
branch       rayane/pr18-merge-main
commit       31abcab   "Merge main (9300875) into the PR #18 branch"
             (merged from Kemerd/VIctory-NVIDIA-RT, PR #19; upstream main merged in is
              trustno1-coder/VIctory-NVIDIA 9300875)
snapshot     the working tree of that commit, unmodified, plus the five files listed below
```

`source/` is that tree as files: 311 files, 9.5 MB, no `target/`, no `.git`, no caches, no binaries.
`applied.diff` is the complete difference between commit `31abcab` and what is in `source/`
(11,693 bytes, 5 files); `git apply --check -R applied.diff` against `source/` succeeds, so the
diff and the tree describe each other exactly.

## The five changed files

```
crates/victory-gpu/src/host.rs          a list that fails to close names the commands it holds (DRED)
crates/victory-gpu/src/host/menu.rs     the status-line copy box is clamped to its canvas (the crash fix)
                                        and the status line is drawn under the numbers panel
crates/victory-gpu/src/host/panel.rs    exposes the panel's pixel height for that placement
crates/victory-gpu/src/list.rs          the title's copy boxes are clamped to the texture they read
scripts/play-foxhound.ps1               the PR19_* opt-out and preset knobs (pieces, VRAM win, HUD, DRED)
```

## Rebuild

```powershell
.\build.ps1 -Source .\source            # cargo build --release -p victory, then report the exe
```

Requirements, as built and measured: Windows 11, MSVC toolchain and Rust (the tree's own
`rust-toolchain`/`Cargo.lock` pin the versions), the Agility SDK pieces the app fetches itself
(`apps/victory` build script). The resulting binary is `source/target/release/victory.exe`.

Two things that are *not* in this repo and cannot be: the title, and a warm cache. The cache is
built once per machine — `victory shaders <game folder>` then, after one recorded run,
`victory warm --used` — and the numbers in `measurements.md` assume it is warm.

## License

`source/LICENSE` is the upstream license, shipped unchanged with the snapshot. Everything added
here (the diff, the launcher wrapper, docs, measurements) carries the same license.
