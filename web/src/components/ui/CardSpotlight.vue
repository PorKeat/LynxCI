<!--
  Adapted from Inspira UI's Card Spotlight (MIT), inspired by Magic UI's Magic Card.
  Source: https://inspira-ui.com/docs/en/components/cards/card-spotlight
  Adapted to be background-agnostic and theme-neutral for LynxCI.
-->
<template>
  <div
    :class="cn('group relative flex size-full overflow-hidden', props.class)"
    @mousemove="handleMouseMove"
    @mouseleave="handleMouseLeave"
  >
    <div :class="cn('relative z-10', slotClass)">
      <slot />
    </div>
    <div
      class="pointer-events-none absolute inset-0"
      :style="{ background: backgroundStyle, opacity: gradientOpacity }"
    />
  </div>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';

import { cn } from '~/lib/utils';

const props = withDefaults(
  defineProps<{
    class?: string;
    slotClass?: string;
    gradientSize?: number;
    gradientColor?: string;
    gradientOpacity?: number;
  }>(),
  {
    class: '',
    slotClass: '',
    gradientSize: 200,
    gradientColor: '#262626',
    gradientOpacity: 0.8,
  },
);

const mouseX = ref(-props.gradientSize * 10);
const mouseY = ref(-props.gradientSize * 10);

function handleMouseMove(event: MouseEvent) {
  const target = event.currentTarget as HTMLElement;
  const rect = target.getBoundingClientRect();
  mouseX.value = event.clientX - rect.left;
  mouseY.value = event.clientY - rect.top;
}

function handleMouseLeave() {
  mouseX.value = -props.gradientSize * 10;
  mouseY.value = -props.gradientSize * 10;
}

const backgroundStyle = computed(
  () =>
    `radial-gradient(circle ${props.gradientSize}px at ${mouseX.value}px ${mouseY.value}px, ${props.gradientColor} 0%, transparent 70%)`,
);
</script>
