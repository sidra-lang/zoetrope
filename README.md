# `zoetrope`

Pure-Sidra **AI-Native Programmatic Motion Graphics & Video Engine** — zero Headless Chrome, zero Node.js, deterministic `frame -> Scene` evaluation, L1 `std.eff.Emit`/`Ask` declarative authoring, unified relative timelines, UFCS fluent builders, SMT-verified geometry/time kernels, native multi-core rendering, and built-in Visual Self-Introspection.

## Architecture

| Layer | Directory | Responsibility |
|---|---|---|
| Timeline & Physics | `src/time/` | Verified `interpolate`, `Story` (`seq`/`act`/`overlap`/`cueAt`), L1 `Ask FrameCtx` (`localSec`/`tween`/`springAt`/`fadeEnvelope`/`theme`), easing curves, `O(1)` closed-form analytical `spring` |
| Declarative Scene & Layout | `src/scene/` | L1 `Emit SceneNode` (`emit`/`layer`/`scene`), UFCS fluent builders (`rect`/`card`/`circle`/`line`/`path`/`text`/`richText`), closed ADTs (`FontWeight`/`TextReveal`/`InspectRole`/`LineStyle`), `Palette` (`obsidian`/`paper`/`zinc`), `vstack`/`hstack`/`inset`, declarative `Camera` (`camKey`/`withCamera`) & `Cursor` (`cursorMove`/`cursorClick`/`emitCursor`), high-level components |
| Offscreen AA Rasterizer & Export | `src/render/` | Pure-Sidra SDF anti-aliased RGBA8 renderer + analytical Gaussian shadows + razor-thin macOS CoreText font mask shim (`native/zoetrope_font_macos.m`) + pure-Sidra RFC 2083 PNG encoder + parallel `ffmpeg` RGBA pipe (60fps MP4 `yuv420p`, palette GIF, Contact Sheet) |
| Web Canvas 2D Backend | `src/web/`, `web/` | Pure-Sidra Canvas 2D scene renderer compiled via `sidra build --target js` + minimal HiDPI/rAF Canvas host (`web/zoetrope-canvas.js`) sharing the exact same `Scene` IR and compositions |
| AI-Native Visual Introspection | `src/inspect/` | Keyframe layout & pixel auditor with closed `IssueCode` ADT (`TextOverflow`, `TextOverlap`, `CardOverlap`, `OutOfBounds`, `BlankFrame`, `AllBlackFrame`) -> structured JSON + Contact Sheet PNG |
| Procedural Audio | `src/audio/` | Orthogonal `Sound` ADT (`KeyClick`, `Pop`, `Whoosh`, `Chime`, `Boing`, `Note`) + relative `cueAt` -> deterministic 44.1 kHz 16-bit stereo WAV muxed into MP4 |
| Built-in Demos & CLI | `src/demos/`, `src/main.sdr` | `loom-shuttle-weave` (30s 5-act Loom Shuttle hero film), `tamp-launch` (39.5s 6-act Tamp close-up film), `dev-launch`, and `social-card` |

## Quick Start

```sh
# Format, typecheck + lint, SMT verify (IEEE/BV + Real + ∞-step protocol), run tests, build native & web targets
sidra fmt --check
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
