<!--
  Adapted from Inspira UI's Aurora Background (MIT).
  Source: https://inspira-ui.com/docs/en/components/backgrounds/aurora-background
  Brand palette and theme handling adapted for LynxCI.
-->
<template>
  <div :class="cn('pointer-events-none absolute inset-0 overflow-hidden', props.class)" :style="auroraStyle">
    <div class="aurora-layer absolute -inset-24" :class="radialGradient ? 'aurora-mask' : ''" />
    <div class="to-wp-background-200/60 absolute inset-0 bg-linear-to-b from-transparent via-transparent" />
  </div>
</template>

<script setup lang="ts">
import { cn } from '~/lib/utils';

const props = withDefaults(
  defineProps<{
    radialGradient?: boolean;
    class?: string;
  }>(),
  {
    radialGradient: true,
  },
);

const auroraStyle: Record<string, string> = {
  '--aurora': 'repeating-linear-gradient(100deg, #f66008 10%, #ffd8b8 15%, #ff8a3d 20%, #ffab73 25%, #d95300 30%)',
};
</script>

<style scoped>
.aurora-layer {
  background-image: var(--aurora);
  background-size: 300% 200%;
  filter: blur(48px) saturate(1.2);
  opacity: 0.3;
  animation: aurora 60s linear infinite;
  will-change: background-position;
}

.aurora-mask {
  mask-image: radial-gradient(ellipse at 50% 0%, black 10%, transparent 72%);
  -webkit-mask-image: radial-gradient(ellipse at 50% 0%, black 10%, transparent 72%);
}

:root[data-theme='dark'] .aurora-layer {
  opacity: 0.22;
}

@keyframes aurora {
  from {
    background-position:
      50% 50%,
      50% 50%;
  }

  to {
    background-position:
      350% 50%,
      350% 50%;
  }
}

@media (prefers-reduced-motion: reduce) {
  .aurora-layer {
    animation: none;
  }
}
</style>
