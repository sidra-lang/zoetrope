---
name: zoetrope
description: Pure-Sidra AI-Native programmatic motion graphics & video engine (`zoetrope.sdr`). Zero headless browser; deterministic `frame -> Scene`, closed-form O(1) springs, CoreText typography, analytical SDF AA rendering, visual self-inspection, and 60fps MP4/GIF export.
---

# Zoetrope Agent Skill

Write programmatic videos and social motion graphics in pure Sidra with **zero browser** and **automated visual self-verification**.

## Mental Model (Pure Function Frame Evaluation)

Every video is a pure function:
```sidra
def myScene(frame: Int, fps: Int): Scene
```
Never mutate state across frames. Because every spring (`spring(frame, fps, stiffness, damping, mass)`) and `interpolate` is deterministic and `O(1)` per frame, Zoetrope renders frames in parallel across CPU cores and guarantees bit-exact reproducibility.

## Essential Workflow for Coding Agents

1. **Define composition & timeline**:
   - `composition(id, width, height, fps, durationInFrames)`
   - Segment acts with `sequence(name, fromFrame, duration)` / `buildSeries([...])` / `stagger(base, step, dur)`
   - Animate values with `interpolateEased(frame, f0, f1, a, b, EaseOutCubic)` or `springDelayed(frame, delay, fps, springSnappy())`
2. **Compose declarative `SceneNode`s**:
   - Primitives: `rectNode`, `rectCard`, `circleNode`, `lineNode`, `dashedLineNode`, `NodePath`, `textNode`, `NodeText`, `NodeRichText`, `groupNode`
   - High-level components: `terminalComponent`, `codeBlockComponent`, `metricCardComponent`, `sparkLineComponent`, `horizontalBarsComponent`
   - Optional synchronized audio cues: `CueKeyClick`, `CueSpringPop`, `CueWhoosh`, `CueChime`
3. **Inspect BEFORE rendering full video (AI-Native Visual Self-Introspection)**:
   ```sh
   ./build/zoetrope inspect <comp> --contact-sheet out/cs.png --json-out out/inspect.json
   ```
   Check `ok == true` and `totalIssues == 0` (catches `text_overflow`, `text_overlap`, `card_overlap`, `out_of_bounds`, `text_clipped`, `blank_frame`, `all_black_frame`). Inspect the Contact Sheet PNG to verify visual rhythm.
4. **Render final 60fps MP4 / GIF**:
   ```sh
   ./build/zoetrope render <comp> --mp4 out/video.mp4 --gif out/preview.gif
   ```

## Design Rules (High-Craft Restraint)

- **Zero cheap gradients**: use flat architectural surfaces (`colObsidianBg`/`colObsidianSurface` or `colPaperBg`/`colPaperCard`), crisp 1px `hairline(...)` borders, and generous whitespace.
- **Restrained elevation**: apply `softShadow(...)` only to floating windows/cards, never to flat inline badges or dividers.
- **Typography hierarchy**: pair `FontDisplay` (tight negative tracking `-1.5..-2.5`) for headlines, `FontSans` for body/Chinese text, and `FontMono` for metrics/eyebrows/code.
- **Verify-First**: keep timeline/layout math wired through `zoetrope.time.kernel` and `zoetrope.scene.geom` verified kernels; run `make all` (`sidra check && make verify && sidra test`).
