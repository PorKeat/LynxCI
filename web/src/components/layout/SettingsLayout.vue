<template>
  <Scaffold :go-back="goBack">
    <template #title>
      <slot name="title">{{ title }}</slot>
    </template>
    <template v-if="$slots.headerActions" #headerActions>
      <slot name="headerActions" />
    </template>

    <div class="flex flex-col gap-4 lg:flex-row lg:items-start">
      <nav
        class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 flex shrink-0 gap-1 overflow-x-auto rounded-xl border p-1.5 backdrop-blur lg:sticky lg:top-24 lg:w-56 lg:flex-col dark:border-white/10"
        :aria-label="title"
      >
        <router-link
          v-for="section in sections"
          :key="section.name"
          :to="section.to"
          class="settings-nav-item"
          :class="{ 'settings-nav-item-active': isActive(section) }"
        >
          <Icon :name="section.icon" class="h-4 w-4 shrink-0" />
          <span class="truncate">{{ section.title }}</span>
        </router-link>
      </nav>

      <div class="min-w-0 flex-1">
        <slot />
      </div>
    </div>
  </Scaffold>
</template>

<script lang="ts" setup>
import { useRoute } from 'vue-router';
import type { RouteLocationRaw } from 'vue-router';

import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import Scaffold from '~/components/layout/scaffold/Scaffold.vue';

export interface SettingsSection {
  name: string;
  title: string;
  icon: IconNames;
  to: RouteLocationRaw;
  match?: string[];
}

defineProps<{
  title: string;
  sections: SettingsSection[];
  goBack?: () => void;
}>();

const route = useRoute();

function isActive(section: SettingsSection) {
  return (section.match ?? [section.name]).includes(String(route.name));
}
</script>

<style scoped>
@reference '~/tailwind.css';

.settings-nav-item {
  @apply text-wp-text-alt-100 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 flex shrink-0 items-center gap-2 rounded-lg px-2.5 py-2 text-sm font-medium whitespace-nowrap transition-colors lg:w-full dark:hover:bg-white/5;
}

.settings-nav-item-active {
  @apply bg-wp-background-100 text-wp-text-100 ring-wp-background-400/60 shadow-sm ring-1 dark:bg-white/5 dark:ring-white/10;
}
</style>
