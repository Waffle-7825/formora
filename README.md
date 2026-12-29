# FORMORA — Packaging Creative Studio

An original packaging-design starter inspired by modern creative SaaS products. This repository is a functional MVP foundation, not a finished commercial Pacdora replacement.

## Included in this build

- Responsive FORMORA homepage and navigation.
- Searchable mockup library with category filtering and favourites.
- Interactive mockup editor: upload artwork (PNG/JPG/WEBP/SVG), adjust product colour, finish, dimensions and scene background.
- PNG concept-preview export.
- Parameter-driven folding-carton concept dieline preview and SVG export.
- Starter scene-builder UI.
- AI brief builder (prepares a brief; does not generate images until a server-side provider is connected).
- Dashboard with local project saving and reopening.
- Optional Supabase email/password auth wiring.
- Render static-site blueprint.
- SQL schema and deployment notes.

## Run locally

Requirements: Node.js 20+ and npm.

```bash
npm install
npm run dev
```

Open the local URL printed by Vite.

Build check:

```bash
npm run build
npm run preview
```

## Deploy publicly on Render

1. Create a GitHub repository and upload this project.
2. In Render choose **New → Static Site** and connect the repository.
3. Use build command `npm install && npm run build`.
4. Use publish directory `dist`.
5. Deploy. The included `render.yaml` contains the same static-site configuration.

Render docs: https://render.com/docs/your-first-deploy and https://vite.dev/guide/static-deploy.html

The frontend is public to anyone with the URL. A free Render static site can host the client, but public access is not the same as cloud accounts, database persistence, AI generation or unlimited compute. Browser-local projects are stored per browser/device only.

## Enable shared accounts and cloud storage

1. Create a Supabase project.
2. Run `supabase/schema.sql` in the Supabase SQL editor.
3. Enable Email auth in Supabase.
4. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` to Render's environment settings and redeploy.
5. Extend the dashboard save/load functions to use the `projects` table and Supabase Storage. Do not expose service-role keys in the browser.

This MVP includes optional Supabase email sign-in wiring. Project save currently uses localStorage; it is not yet synced to Supabase.

## AI generation

The AI Designer currently creates a structured brief only. To generate real images, create a backend endpoint that calls an image-generation provider using a secret key stored server-side. Add authentication, per-user quotas, rate limiting, moderation, cost limits and storage before making it public. Never put a provider secret in a `VITE_` variable.

## Dieline accuracy warning

The SVG export is a concept layout for a simple four-panel folding carton. It is not production-validated and does not include all structural engineering details, manufacturing tolerances, board-caliper compensation, crease allowances, locking tabs or vendor-specific glue geometry. Do not send it directly to manufacturing. Validate with a packaging engineer or supplier.

## Important limitations / next development phase

- The 3D product preview in this MVP is a CSS-based interactive concept preview, not a physically based Three.js renderer.
- Full GLB/GLTF import, texture UV mapping, camera controls, object transforms and photorealistic rendering remain to be implemented.
- PDF/DXF export is not included; SVG and PNG concept exports are included.
- AI artwork and AI background generation need a provider integration and backend.
- Supabase cloud project persistence, Google OAuth, password reset, user profile and storage policies need completion.
- Team collaboration, payments, premium plans and production-grade usage metering are not included.
- The free Render web-service tier can spin down after inactivity; free-tier quotas and availability can change. A public app may need paid resources as usage grows.

## Suggested architecture for the production version

- Frontend: React + TypeScript + Vite.
- 3D: Three.js / React Three Fiber + Drei, GLB/GLTF models and UV-mapped artwork.
- 2D editor: Konva or Fabric.
- Auth/data: Supabase Auth + PostgreSQL + Row Level Security + Supabase Storage.
- Backend: FastAPI on Render for AI calls, exports and protected business logic.
- Frontend hosting: Render Static Site.
- Database: Supabase managed Postgres.

## Folder structure

```text
formora/
├── public/
├── src/
│   ├── App.tsx
│   ├── main.tsx
│   ├── styles.css
│   └── supabase.ts
├── supabase/
│   └── schema.sql
├── .env.example
├── index.html
├── package.json
├── render.yaml
├── tsconfig*.json
└── vite.config.ts
```
