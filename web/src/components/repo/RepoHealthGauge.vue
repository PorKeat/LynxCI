<template>
  <div role="img" :aria-label="ariaLabel" class="relative">
    <svg viewBox="0 0 120 120" class="h-full w-full -rotate-90" aria-hidden="true">
      <circle
        cx="60"
        cy="60"
        r="52"
        fill="none"
        stroke="currentColor"
        :stroke-width="strokeWidth"
        class="text-wp-control-neutral-300/60 dark:text-white/15"
      />
      <circle
        v-if="rate !== null && rate > 0"
        cx="60"
        cy="60"
        r="52"
        fill="none"
        stroke="currentColor"
        :stroke-width="strokeWidth"
        stroke-linecap="round"
        :stroke-dasharray="circumference"
        :stroke-dashoffset="dashOffset"
        class="text-wp-state-ok-100 transition-[stroke-dashoffset] duration-700 ease-out"
      />
    </svg>
    <div class="pointer-events-none absolute inset-0 flex items-center justify-center">
      <span class="text-wp-text-100 text-2xl font-semibold tracking-tight">
        {{ rate === null ? $t('repo.cockpit.no_data') : `${rate}%` }}
      </span>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed } from 'vue';

const props = defineProps<{
  rate: number | null;
  label: string;
}>();

const strokeWidth = 10;
const radius = 52;
const circumference = 2 * Math.PI * radius;

const dashOffset = computed(() => {
  const value = Math.min(100, Math.max(0, props.rate ?? 0));
  return circumference * (1 - value / 100);
});

const ariaLabel = computed(() => (props.rate === null ? props.label : `${props.rate}% ${props.label}`));
</script>
