# Agent guide

This file is for coding agents (Claude Code, CI assistants, and similar tools) working in this
repository. Read it before changing the UI.

## UI component policy

For new or redesigned UI in `web/`, use components from these two libraries:

- **Inspira UI** — <https://inspira-ui.com/docs/en/components>
- **Vue Bits** — <https://vue-bits.dev/>

Both are copy-in component collections. Do not add a second UI framework. Pull the component
source into [`web/src/components/ui/`](web/src/components/ui/), adapt it to the LynxCI brand, and
keep the upstream attribution header.

### Required adaptations

- Use Tailwind CSS 4 and the existing `wp-*` theme tokens (see [`web/src/tailwind.css`](web/src/tailwind.css)
  and [`web/src/style.css`](web/src/style.css)). Do not introduce shadcn/zinc variables.
- Use `cn()` from [`web/src/lib/utils/index.ts`](web/src/lib/utils/index.ts) for class merging.
- Respect `prefers-reduced-motion` for every animation.
- Keep components responsive at mobile widths and keyboard accessible.
- Shape language: use crisp 8–12px radii for cards and controls, and reserve fully rounded pills
  for small badges. Avoid 0-radius except for a deliberate brutalist treatment.
- Add only the dependencies the component actually needs (`motion-v`, `clsx`,
  `tailwind-merge` are already installed).
- Preserve upstream license/attribution headers. Inspira UI is MIT. Vue Bits is MIT + Commons
  Clause: it may be used inside the app, but the components themselves must not be sold or
  redistributed as a standalone library, bundle, or port. See
  [`web/src/components/ui/README.md`](web/src/components/ui/README.md).

### Current usage

The login page ([`web/src/views/Login.vue`](web/src/views/Login.vue)) demonstrates the intended
style:

- Vue Bits **Letter Glitch** for the animated letterfield backdrop
- Inspira UI **Card Spotlight** for the cursor-following card glow
- Inspira UI **Text Generate Effect** for the heading
- Inspira UI **Shimmer Button** for the forge sign-in action
- Vue Bits **Star Border** around the login card
- Vue Bits **Shiny Text** for the build/test/deploy tagline

When adding a new page or feature, prefer these libraries for animated backgrounds, spotlight
cards, shimmer buttons, text effects, and border glows. Keep effects purposeful: one background
effect and one border/text effect is usually enough.

## Verification

Run from `web/`:

```bash
pnpm lint
pnpm typecheck
pnpm build
pnpm exec vitest run
```

For backend changes, also run the relevant `go test -tags test ./...` packages.
