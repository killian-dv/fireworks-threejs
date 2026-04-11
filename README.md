# Fireworks — Three.js Journey

Quick recap of the **Fireworks** lesson from [Three.js Journey](https://threejs-journey.com/) by Bruno Simon.

## What this project covers

This project builds **GPU fireworks** as a **`Points`** system with a **custom `ShaderMaterial`**. Each burst is **thousands of particles** laid out in a **spherical shell** in CPU-side buffers, then **animated entirely in the vertex shader** from a single **`uProgress`** uniform (driven by **GSAP**). The look combines **soft particle textures**, **per-particle size and timing variation**, **additive blending**, and a **physically based sky** for context—not a mesh explosion with geometry fragments.

- **`ShaderMaterial`** with external **`.glsl`** files (via **Vite** + **`vite-plugin-glsl`**) keeps the firework logic readable; **`#include`** pulls in **`remap.glsl`** and Three’s **`tonemapping_fragment`** / **`colorspace_fragment`** for consistent output.
- **Initialization** fills **`position`**, **`aSize`**, and **`aTimeMultiplier`** attributes from **random spherical coordinates** so each particle has its own direction, scale, and **staggered timeline** when **`uProgress`** advances.
- **Vertex shader** phases: **radial expansion** (scaled position with eased progress), **gravity-like falloff** on **Y**, **point size envelope** (open then shrink), **twinkling** via **`sin`**, and **perspective-correct `gl_PointSize`** using **resolution** and **view depth**; tiny points are culled by pushing **`gl_Position`** off-screen for stability on some GPUs.
- **Fragment shader** samples a **grayscale particle texture** with **`gl_PointCoord`**, tints with **`uColor`**, and uses **alpha** from the texture’s red channel.
- **Transparency** uses **`transparent: true`**, **`depthWrite: false`**, and **`AdditiveBlending`** so overlapping sparks read as **light accumulation**.
- **Scene**: **`Sky`** from Three’s addons with **`lil-gui`** for atmosphere and exposure; **`OrbitControls`**; **click** spawns new random bursts; **GSAP** tweens **`uProgress`** and **disposes** geometry/material on completion.

## What I built

- **`createFirework`**: builds **`BufferGeometry`** with **`position`**, **`aSize`**, **`aTimeMultiplier`**; loads one of several **`/particles/*.png`** textures with **`flipY = false`** for correct **`gl_PointCoord`** sampling.
- **`ShaderMaterial`** uniforms: **`uSize`**, **`uResolution`**, **`uTexture`**, **`uColor`**, **`uProgress`**; **`depthWrite: false`**, **`AdditiveBlending`**.
- **Vertex**: **`remap`** to slice **`uProgress * aTimeMultiplier`** into **explode**, **fall**, **size**, and **twinkle** windows; **`pow`** easing on explode/fall progress; **`min`** of two remaps for a **size curve** that peaks mid-burst; **`sin(progress * 30.0)`** for sparkle strength modulated by **`twinklingProgress`**.
- **Fragment**: **`texture2D(uTexture, gl_PointCoord).r`** as alpha; **`vec4(uColor, textureAlpha)`** plus Three includes for **tone mapping** and **color space**.
- **`createRandomFirework`**: random **count**, **origin**, **base size**, **texture**, **burst radius**, and **HSL color**; wired to **window click** after an initial burst.
- **Debug / environment**: **`Sky`** uniforms (turbidity, Rayleigh, Mie, sun angles) and **renderer exposure** via **`lil-gui`**.

## What I learned

### 1) Fireworks as points + shaders, not debris meshes

- A practical **firework** in real time is often **`Points`**: one draw call, **simple quads** rasterized as **sprites** (`gl_PointCoord`), and **math-driven motion** in the vertex stage. You get **density** and **variation** from buffer attributes, not from duplicating geometry.

### 2) One progress uniform, many timelines

- Driving **`uProgress`** from **0 → 1** with **GSAP** keeps the **CPU** cheap; multiplying by **`aTimeMultiplier`** per particle **desynchronizes** lifetimes so the burst feels **organic** instead of a single rigid pulse.

### 3) Remap: sequencing effects on a single timeline

- **`remap`** maps sub-ranges of **`progress`** to **0–1** for each phase (**explosion**, **fall**, **size**, **twinkle**). Overlapping windows let **expansion**, **gravity**, and **sparkle** coexist without juggling many uniforms.

### 4) Point size in screen space

- **`gl_PointSize`** must account for **`uResolution.y`**, **per-particle `aSize`**, **animation factors**, and **perspective** (`1.0 / -viewPosition.z`) so particles stay **visually consistent** at different distances. Clamping **very small** sizes avoids **driver quirks** on some platforms.

### 5) Additive particles and depth

- **`depthWrite: false`** avoids **Z-fighting** and harsh **self-occlusion** between transparent sparks; **additive** blending sells **emissive** sparks stacking on top of each other and the **sky**.

### 6) Modular GLSL with Vite

- **`#include ../includes/remap.glsl`** reuses a small **utility** across lessons; **`vite-plugin-glsl`** inlines it at build time so the shader stays **clean** in the editor.

## Run the project

```bash
npm install
npm run dev
```

## Credits

Part of the **Three.js Journey** course by Bruno Simon.
