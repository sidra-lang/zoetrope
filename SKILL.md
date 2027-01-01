---
name: zoetrope
description: Pure-Sidra AI-Native programmatic motion graphics & video engine (`zoetrope`). Zero headless browser; L1 `std.eff.Emit`/`Ask` declarative authoring, unified relative `Story` timelines, UFCS fluent builders, closed-form O(1) springs, CoreText typography, analytical SDF AA rendering, visual self-inspection, and 60fps MP4/GIF/Web Canvas export.
---

# Zoetrope Agent Skill

Write programmatic videos and social motion graphics in pure Sidra with **zero browser** and **automated visual self-verification**.

## Mental Model (Sidra Taste Declarative Authoring)

Every film is a unified relative `Story` (`seq([act(...).withAudio(...), ...])`) evaluated deterministically via L1 `std.eff.Emit` + `std.eff.Ask`:

```sidra
def myStory(): Story =
  seq([
    act(6.0, () -> {
      let p = theme();
      let s = springAt(0.2, springSnappy());
      card(480.0, 220.0).id("hero.card").at(120.0, 140.0).radius(18.0)
        .fill(p.surface).hairline(p.hairline).elevation(20.0, 40.0, 64).emit();
      text("Pure Sidra Motion").id("hero.title").at(152.0, 180.0)
        .display().size(48.0).weight(Bold).color(p.text)
        .translate(0.0, (1.0 - s) * 20.0).opacity(s).emit()
    }).named("hero").withAudio(() -> {
      cueAt(0.2, pop(440.0).vol(0.4))
    }),
  ])
```

Changing an act's duration automatically shifts all downstream acts, audio cues, and relative keyframes (`storyKeyframes`) — zero manual global-frame arithmetic.

## Essential Workflow for Coding Agents

1. **Define unified relative `Story`**:
   - Compose acts with `seq([act(durSec, renderFn).named("...").overlap(sec).withAudio(() -> { cueAt(...); ... }), ...])`
   - Read implicit time & palette via L1 `Ask FrameCtx`: `localSec()`, `localFrame()`, `tween(s0, s1, a, b, OutCubic)`, `springAt(delaySec, springSnappy())`, `fadeEnvelope(inSec, outSec)`, `theme()`, `withTheme(pal, ...)`
   - Derive `storyComposition(...)`, `storyAudioCues(...)`, `storyKeyframes(...)`, and `renderStory(...)` from the single `Story`
2. **Compose nodes with L1 `Emit` + UFCS fluent chains**:
   - Primitives: `rect(w, h)`, `card(w, h)`, `circle(r)`, `line(...)`, `dashedLine(...)`, `path(pts)`, `polygon(pts)`, `text(s)`, `richText(spans)`, `layer(id, () -> { ... })`
   - Fluent modifiers: `.id(...)`, `.at(x, y)`, `.radius(r)`, `.pill()`, `.fill(c)`, `.hairline(c)`, `.stroke(c, w)`, `.elevation(oy, blur, a)`, `.sans()`/`.mono()`/`.display()`, `.size(s)`, `.weight(Bold)`, `.align(Center)`, `.reveal(Chars(n))`, `.highlight(word, col)`, `.translate(...)`, `.scaleUniform(...)`, `.opacity(...)`, `.clip(bounds(...))`, `.emit()`
   - Standard layout & choreography primitives: `vstack`/`hstack`/`inset`, `emitBadge`/`emitPulseDot`, declarative `Camera` (`camKey`/`evalCamera`/`withCamera`), declarative `Cursor` (`cursorMove`/`cursorClick`/`emitCursor`/`emitCursorRipple`)
3. **Inspect BEFORE rendering full video (AI-Native Visual Self-Introspection)**:
   ```sh
   ./build/zoetrope inspect <comp> --contact-sheet out/cs.png --json-out out/inspect.json
   ```
   Check `ok == true` and `totalIssues == 0` (`TextOverflow`, `TextOverlap`, `CardOverlap`, `OutOfBounds`, `BlankFrame`, `AllBlackFrame`).
4. **Render final 60fps MP4 / GIF or Web Canvas 2D**:
   ```sh
   ./build/zoetrope render <comp> --mp4 out/video.mp4 --gif out/preview.gif
   make web-loom
   ```

## Design Rules (High-Craft Restraint)

- **Zero cheap gradients**: use cohesive `Palette` presets (`obsidian()`, `paper()`, `zinc()`), crisp 1px `.hairline(...)` borders, and generous whitespace.
- **Restrained elevation**: apply `.elevation(...)` / `.shadow(...)` only to floating windows/cards, never to flat inline badges or dividers.
- **Zero sentinels & magic ints**: use `FontWeight` (`Light`/`Regular`/`Medium`/`SemiBold`/`Bold`/`ExtraBold`), `TextReveal` (`Full`/`Chars(n)`), `InspectRole` (`Surface`/`Card`), `LineStyle` (`Solid`/`Dashed`), and `Option` instead of `-1`/`0`/bare strings.
- **Verify-First**: keep timeline/layout math wired through `zoetrope.time.kernel` and `zoetrope.scene.geom` verified kernels; run `sidra fmt --check && make all`.
