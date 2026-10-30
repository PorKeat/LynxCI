<template>
  <component
    :is="to === undefined ? 'button' : httpLink ? 'a' : 'router-link'"
    v-bind="btnAttrs"
    class="focus-visible:ring-int-wp-primary-400/30 relative flex h-9 shrink-0 cursor-pointer items-center justify-center gap-2 overflow-hidden rounded-lg border px-3.5 text-sm font-medium whitespace-nowrap transition-all duration-150 focus-visible:ring-2 focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50"
    :class="{
      'border-wp-background-400/70 bg-wp-background-100/70 text-wp-text-100 hover:border-int-wp-primary-400/30 hover:bg-wp-control-neutral-100/80 dark:border-white/10 dark:bg-white/5 dark:hover:bg-white/10':
        color === 'gray',
      'border-wp-background-400/60 bg-wp-background-200/60 text-wp-text-100 hover:border-int-wp-primary-400/40 hover:bg-wp-control-neutral-100/70 dark:border-white/10 dark:bg-white/5 dark:hover:bg-white/10':
        color === 'glass',
      'border-int-wp-primary-600/70 from-int-wp-primary-400 via-int-wp-primary-500 to-int-wp-primary-600 text-wp-primary-text-100 bg-linear-to-br shadow-[0_8px_20px_-10px_rgba(246,96,8,0.9)] hover:-translate-y-px hover:shadow-[0_10px_24px_-10px_rgba(246,96,8,1)] hover:brightness-110 active:translate-y-0':
        color === 'primary',
      'border-wp-state-ok-100/30 bg-wp-state-ok-100/10 text-wp-state-ok-100 hover:bg-wp-state-ok-100/20':
        color === 'green',
      'border-wp-state-info-100/30 bg-wp-state-info-100/10 text-wp-state-info-100 hover:bg-wp-state-info-100/20':
        color === 'blue',
      'border-wp-error-100/30 bg-wp-error-100/10 text-wp-error-100 hover:bg-wp-error-100/20': color === 'red',
      ...passedClasses,
    }"
    :title="title"
    :disabled="disabled"
  >
    <slot>
      <Icon v-if="startIcon" :name="startIcon" class="h-4! w-4!" :class="{ invisible: isLoading }" />
      <span :class="{ invisible: isLoading }">{{ text }}</span>
      <Icon v-if="endIcon" :name="endIcon" class="h-4! w-4!" :class="{ invisible: isLoading }" />
      <div v-if="isLoading" class="absolute inset-0 flex items-center justify-center" :class="loadingClass">
        <Icon name="spinner" class="h-5 w-5" />
      </div>
    </slot>
  </component>
</template>

<script lang="ts" setup>
import { computed, useAttrs } from 'vue';
import type { RouteLocationRaw } from 'vue-router';

import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';

const props = withDefaults(
  defineProps<{
    text?: string;
    title?: string;
    disabled?: boolean;
    to?: RouteLocationRaw;
    color?: 'blue' | 'green' | 'red' | 'gray' | 'primary' | 'glass';
    startIcon?: IconNames;
    endIcon?: IconNames;
    isLoading?: boolean;
  }>(),
  {
    text: undefined,
    title: undefined,
    to: undefined,
    color: 'gray',
    startIcon: undefined,
    endIcon: undefined,
  },
);

const httpLink = computed(() => typeof props.to === 'string' && props.to.startsWith('http'));

const btnAttrs = computed(() => {
  if (props.to === null) {
    return { type: 'button' };
  }

  if (httpLink.value) {
    return { href: props.to };
  }

  return { to: props.to };
});

const loadingClass = computed(() => {
  switch (props.color) {
    case 'primary':
      return 'bg-int-wp-primary-500/80';
    case 'green':
      return 'bg-wp-state-ok-100/20';
    case 'blue':
      return 'bg-wp-state-info-100/20';
    case 'red':
      return 'bg-wp-error-100/20';
    default:
      return 'bg-wp-background-100/80 dark:bg-wp-background-200/80';
  }
});

const attrs = useAttrs();
const passedClasses = computed(() => {
  const classes: Record<string, boolean> = {};
  const origClass = (attrs.class as string) || '';
  origClass.split(' ').forEach((c) => {
    classes[c] = true;
  });
  return classes;
});
</script>
