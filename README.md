# `zoetrope`

Pure-Sidra **AI-Native Programmatic Motion Graphics & Video Engine** — zero Headless Chrome, zero Node.js, deterministic `frame -> Scene` evaluation, SMT-verified timeline & layout kernels, native multi-core rendering, and built-in Visual Self-Introspection.

## Architecture

| Layer | Directory | Responsibility |
|---|---|---|
| Timeline & Physics | `src/time/` | Verified `interpolate`, `Sequence`, `Series`, `Stagger`, easing curves, `O(1)` closed-form analytical `spring` |
| Declarative Scene & UI | `src/scene/` | `Canvas`, `Rect`, `Circle`, `Line`, `Path`, `Text`, `RichText`, `Group` (2D+2.5D transform/clip), `Terminal`, `CodeBlock`, `MetricCounter`, `SparkChart` |
| Offscreen AA Rasterizer & Export | `src/render/` | Pure-Sidra SDF anti-aliased RGBA8 renderer + analytical Gaussian shadows + razor-thin macOS CoreText font mask shim (`native/zoetrope_font_macos.m`) + pure-Sidra RFC 2083 PNG encoder + parallel `ffmpeg` RGBA pipe (60fps MP4 `yuv420p`, palette GIF, Contact Sheet) |
| Web Canvas 2D Backend | `src/web/`, `web/` | Pure-Sidra Canvas 2D scene renderer compiled via `sidra build --target js` + minimal HiDPI/rAF Canvas host (`web/zoetrope-canvas.js`) sharing the exact same `Scene` IR and compositions |
| AI-Native Visual Introspection | `src/inspect/` | Keyframe layout & pixel auditor detecting `text_overflow`, `text_overlap`, `card_overlap`, `out_of_bounds`, `text_clipped`, `blank_frame`, and `all_black_frame` -> structured JSON + Contact Sheet PNG |
| Procedural Audio | `src/audio/` | Deterministic 44.1 kHz 16-bit stereo WAV synthesizer (key clicks, spring pops, transition whoosh, closing chime) muxed into MP4 |
| Built-in Demos & CLI | `src/demos/`, `src/main.sdr` | `dev-launch`, `social-card`, `loom-launch`, and `loom-shuttle-weave` (1920×1080 @ 60fps, 30s) |

## Quick Start

```sh
# Typecheck, SMT verify (IEEE/BV + Real + ∞-step protocol), run tests, build native & web targets
make all

# Build the Loom 30s 5-act Web Canvas 2D bundle (`dist/web/loom-shuttle-weave.js` + `zoetrope-canvas.js`)
make web-loom

# Rebuild and sync the Web Canvas 2D bundle directly into `~/code/loom/site/assets/`
make sync-loom-site LOOM_SITE=../loom/site

# Render built-in native demos (MP4 + GIF + Contact Sheet + Keyframe PNGs + Inspect JSON)
make demos

# Run visual self-inspection directly
./build/zoetrope inspect loom-shuttle-weave --contact-sheet out/cs.png
```
