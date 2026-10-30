<!--
  Adapted from Vue Bits' Star Border (MIT + Commons Clause).
  Source: https://vue-bits.dev/components/star-border
  Adapted to wrap arbitrary content with the LynxCI brand glow.
-->
<template>
  <component
    :is="as"
    :class="cn('relative inline-block overflow-hidden', customClass)"
    v-bind="restAttrs"
    :style="outerStyle"
  >
    <div
      class="animate-star-movement-bottom absolute right-[-250%] bottom-[-12px] z-0 h-[55%] w-[300%] rounded-full opacity-60"
      :style="rayStyle"
    />
    <div
      class="animate-star-movement-top absolute top-[-12px] left-[-250%] z-0 h-[55%] w-[300%] rounded-full opacity-60"
      :style="rayStyle"
    />
    <div class="relative z-10 h-full w-full overflow-hidden" :style="innerStyle">
      <slot />
    </div>
  </component>
</template>

<script setup lang="ts">
import { computed, useAttrs } from 'vue';

import { cn } from '~/lib/utils';

interface StarBorderProps {
  as?: string;
  customClass?: string;
  color?: string;
  speed?: string;
  thickness?: number;
  radius?: string;
}

const props = withDefaults(defineProps<StarBorderProps>(), {
  as: 'div',
  customClass: '',
  color: '#f66008',
  speed: '8s',
  thickness: 2,
  radius: '1.5rem',
});

const restAttrs = useAttrs();

const outerStyle = computed(() => {
  const style = (restAttrs.style as Record<string, string>) || {};
  return {
    ...style,
    padding: `${props.thickness}px`,
    borderRadius: `calc(${props.radius} + ${props.thickness}px)`,
  };
});

const innerStyle = computed(() => ({ borderRadius: props.radius }));

const rayStyle = computed(() => ({
  background: `radial-gradient(circle, ${props.color}, transparent 24%)`,
  animationDuration: props.speed,
}));
</script>

<style scoped>
@keyframes star-movement-bottom {
  0% {
    transform: translate(0%, 0%);
    opacity: 1;
  }

  100% {
    transform: translate(-100%, 0%);
    opacity: 0;
  }
}

@keyframes star-movement-top {
  0% {
    transform: translate(0%, 0%);
    opacity: 1;
  }

  100% {
    transform: translate(100%, 0%);
    opacity: 0;
  }
}

.animate-star-movement-bottom {
  animation: star-movement-bottom linear infinite alternate;
}

.animate-star-movement-top {
  animation: star-movement-top linear infinite alternate;
}

@media (prefers-reduced-motion: reduce) {
  .animate-star-movement-bottom,
  .animate-star-movement-top {
    animation: none;
    opacity: 0.25;
  }
}
</style>
