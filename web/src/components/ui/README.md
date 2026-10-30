# Animated UI components

These components are adapted, copy-in components from two Vue animation libraries. They are kept
local so the LynxCI brand tokens, accessibility behavior, and reduced-motion handling can be
applied consistently.

| Component | Upstream | License |
| --- | --- | --- |
| `AuroraBackground.vue` | [Inspira UI — Aurora Background](https://inspira-ui.com/docs/en/components/backgrounds/aurora-background) | MIT |
| `ShimmerButton.vue` | [Inspira UI — Shimmer Button](https://inspira-ui.com/docs/en/components/buttons/shimmer-button) | MIT |
| `TextGenerateEffect.vue` | [Inspira UI — Text Generate Effect](https://inspira-ui.com/docs/en/components/text-animations/text-generate-effect) | MIT |
| `StarBorder.vue` | [Vue Bits — Star Border](https://vue-bits.dev/components/star-border) | MIT + Commons Clause |
| `ShinyText.vue` | [Vue Bits — Shiny Text](https://vue-bits.dev/components/shiny-text) | MIT + Commons Clause |
| `LetterGlitch.vue` | [Vue Bits — Letter Glitch](https://vue-bits.dev/components/letter-glitch) | MIT + Commons Clause |
| `CardSpotlight.vue` | [Inspira UI — Card Spotlight](https://inspira-ui.com/docs/en/components/cards/card-spotlight) | MIT |

Vue Bits' license permits use inside an application but does **not** permit selling or
redistributing the components themselves as a standalone library, bundle, or port. Keep the
attribution headers intact. The upstream notices are included in
[`LICENSE-inspira-ui.txt`](LICENSE-inspira-ui.txt) and [`LICENSE-vue-bits.md`](LICENSE-vue-bits.md).

## Conventions

- Use the LynxCI `wp-*` Tailwind tokens instead of raw shadcn/zinc theme classes.
- Use `cn()` from `~/lib/utils` for class merging.
- Respect `prefers-reduced-motion`.
- Keep dependencies minimal: `motion-v`, `clsx`, and `tailwind-merge` are the only additions
  needed by these components.
