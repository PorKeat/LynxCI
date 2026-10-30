<template>
  <component
    :is="to ? 'router-link' : clickable ? 'button' : 'div'"
    :to="to"
    class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 focus-visible:ring-int-wp-primary-400/30 flex w-full items-center gap-3 overflow-hidden rounded-xl border p-3 text-sm backdrop-blur transition-colors focus-visible:ring-2 focus-visible:outline-none dark:border-white/10"
    :class="{
      'hover:border-int-wp-primary-400/40 hover:bg-wp-control-neutral-100/70 dark:hover:bg-wp-control-neutral-200/70 cursor-pointer':
        clickable || to,
    }"
  >
    <slot />
  </component>
</template>

<script lang="ts" setup>
import type { RouteLocationRaw } from 'vue-router';

defineProps<{
  clickable?: boolean;
  to?: RouteLocationRaw;
}>();
</script>
