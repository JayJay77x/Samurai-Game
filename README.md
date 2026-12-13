# Samurai — Before the Storm

A playable, cinematic browser prototype based on the Samurai Game creative foundation. The opening follows ten-year-old Haruto through one ordinary morning at the family estate in fictional Hoshina Valley.

## Play

```bash
npm install
npm run dev
```

Open the local Vite address shown in the terminal. Build the static Vercel-ready app with:

```bash
npm run build
```

Vercel settings: **Vite**, build command `npm run build`, output directory `dist`.

## Controls

- **W / A / S / D** or arrow keys — walk
- **Shift** — run
- **E** — talk or examine
- **Space** — practice a cut during Renji’s lesson
- **Drag the world** — rotate the camera
- **P** — pause, **H** — show the field notes, **Esc** — close or pause

## What’s in this prototype

- A real-time Three.js valley and samurai estate, with a moving third-person camera, shadows, fog, ambient motion, a garden pond, the village road, and the old bridge.
- A short opening story with Haruto, Renji, Hana, Chiyo, Masanori, and Genzō; conversations, a three-cut practice sequence, and a small mystery for the family to notice together.
- An original panoramic Hoshina Valley environment image in `public/assets/`.

This is an early web-game prototype, not a finished Unreal Engine 5.4 production. Its 3D characters and architecture are currently built from procedural meshes; the project’s longer-term visual target remains a properly authored, high-fidelity asset pipeline.
