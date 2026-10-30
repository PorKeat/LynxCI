<template>
  <nav
    class="border-wp-background-400/60 bg-wp-background-100/95 dark:bg-wp-background-300/95 fixed right-0 bottom-0 left-0 z-30 flex border-t pb-[env(safe-area-inset-bottom)] backdrop-blur-xl lg:hidden dark:border-white/10"
  >
    <router-link
      :to="{ name: 'repos' }"
      class="mobile-nav-item"
      :class="{ 'mobile-nav-item-active': isReposActive }"
      :aria-label="$t('repositories.title')"
    >
      <Icon name="list-group" class="h-5 w-5" />
      <span>{{ $t('repos') }}</span>
    </router-link>

    <button
      type="button"
      class="mobile-nav-item relative"
      :class="{ 'mobile-nav-item-active': feedOpen }"
      :aria-label="$t('pipeline_feed')"
      @click="toggleFeed"
    >
      <Icon name="pulse" class="h-5 w-5" />
      <span>{{ $t('repo.activity') }}</span>
      <span
        v-if="activePipelines.length > 0"
        class="bg-int-wp-primary-400 text-wp-primary-text-100 absolute top-1 right-4 flex h-4 min-w-4 items-center justify-center rounded-full px-1 text-[9px] font-semibold"
      >
        {{ activePipelines.length }}
      </span>
    </button>

    <button type="button" class="mobile-nav-item" :aria-label="$t('command_palette.title')" @click="openPalette">
      <Icon name="search" class="h-5 w-5" />
      <span>{{ $t('command_palette.search') }}</span>
    </button>

    <router-link
      :to="{ name: user ? 'user' : 'login' }"
      class="mobile-nav-item"
      :class="{ 'mobile-nav-item-active': isUserActive }"
      :aria-label="$t('settings')"
    >
      <Icon name="user" class="h-5 w-5" />
      <span>{{ $t('settings') }}</span>
    </router-link>
  </nav>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useRoute } from 'vue-router';

import Icon from '~/components/atomic/Icon.vue';
import useCommandPalette from '~/compositions/useCommandPalette';
import useConfig from '~/compositions/useConfig';
import usePipelineFeed from '~/compositions/usePipelineFeed';

const route = useRoute();
const { user } = useConfig();
const { open: openPalette } = useCommandPalette();
const { activePipelines, isOpen: feedOpen, toggle: toggleFeed } = usePipelineFeed();

const isReposActive = computed(() => route.path.startsWith('/repos'));
const isUserActive = computed(() => route.path.startsWith('/user'));
</script>

<style scoped>
@reference '~/tailwind.css';

.mobile-nav-item {
  @apply text-wp-text-alt-100 flex flex-1 flex-col items-center gap-0.5 py-2 text-[10px] font-medium transition-colors;
}

.mobile-nav-item-active {
  @apply text-int-wp-primary-400;
}
</style>
