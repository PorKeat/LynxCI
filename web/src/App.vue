<template>
  <div
    class="app bg-wp-background-100 dark:bg-wp-background-300 m-auto flex h-full w-full flex-col"
    :class="{ 'density-compact': density === 'compact' }"
  >
    <router-view v-if="layout === 'blank'" />
    <template v-else>
      <Navbar />
      <div class="flex min-h-0 flex-1">
        <WorkspaceSidebar v-if="!focusMode" />
        <main
          class="relative flex min-h-0 min-w-0 flex-1 bg-[radial-gradient(circle_at_15%_-10%,rgba(246,96,8,0.05),transparent_42%)] dark:bg-[radial-gradient(circle_at_15%_-10%,rgba(246,96,8,0.08),transparent_42%)]"
        >
          <div id="scroll-component" class="flex min-w-0 grow flex-col overflow-x-hidden overflow-y-auto">
            <router-view />
          </div>
          <Transition name="fade">
            <div
              v-if="pipelineFeedOpen"
              class="absolute inset-0 z-40 bg-black/25 backdrop-blur-[2px]"
              aria-hidden="true"
              @click="closePipelineFeed"
            />
          </Transition>
          <transition name="slide-right">
            <PipelineFeedSidebar
              class="dark:shadow-wp-background-500 absolute top-0 right-0 bottom-0 w-full max-w-80 border-l shadow-lg xl:max-w-96"
            />
          </transition>
        </main>
      </div>
      <Transition name="fade">
        <div
          v-if="mobileSidebarOpen && !focusMode"
          class="sidebar-backdrop fixed inset-0 z-40 bg-black/60 backdrop-blur-sm lg:hidden"
          aria-hidden="true"
          @click="closeMobileSidebar"
        />
      </Transition>
      <Transition name="focus-exit">
        <button
          v-if="focusMode"
          type="button"
          class="border-wp-background-400/70 bg-wp-background-100/90 text-wp-text-100 hover:border-int-wp-primary-400/40 hover:bg-wp-control-neutral-100 dark:bg-wp-background-300/90 fixed right-4 bottom-4 z-40 inline-flex items-center gap-2 rounded-full border px-4 py-2 text-xs font-medium shadow-xl backdrop-blur-xl sm:right-6 sm:bottom-6 dark:border-white/10"
          :title="$t('workspace.exit_focus_mode')"
          :aria-label="$t('workspace.exit_focus_mode')"
          @click="exitFocusMode"
        >
          <Icon name="exit-fullscreen" class="text-int-wp-primary-400 h-4 w-4" />
          {{ $t('workspace.exit_focus_mode') }}
        </button>
      </Transition>
      <CommandPalette />
    </template>
    <notifications position="bottom right" />
  </div>
</template>

<script lang="ts" setup>
import { onKeyStroke } from '@vueuse/core';
import { computed, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';

import Icon from '~/components/atomic/Icon.vue';
import CommandPalette from '~/components/layout/CommandPalette.vue';
import WorkspaceSidebar from '~/components/layout/WorkspaceSidebar.vue';
import Navbar from '~/components/layout/header/Navbar.vue';
import PipelineFeedSidebar from '~/components/pipeline-feed/PipelineFeedSidebar.vue';
import useApiClient from '~/compositions/useApiClient';
import useMobileSidebar from '~/compositions/useMobileSidebar';
import useNotifications from '~/compositions/useNotifications';
import usePipelineFeed from '~/compositions/usePipelineFeed';
import useUserConfig from '~/compositions/useUserConfig';

const route = useRoute();
const apiClient = useApiClient();
const { notify } = useNotifications();
const { userConfig, setUserConfig } = useUserConfig();
const { isOpen: mobileSidebarOpen, close: closeMobileSidebar } = useMobileSidebar();
const { isOpen: pipelineFeedOpen, close: closePipelineFeed } = usePipelineFeed();
const i18n = useI18n();

// eslint-disable-next-line promise/prefer-await-to-callbacks
apiClient.setErrorHandler((err) => {
  if (err.status === 404) {
    notify({ title: i18n.t('errors.not_found'), type: 'error' });
    return;
  }
  notify({ title: err.message || i18n.t('unknown_error'), type: 'error' });
});

const layout = computed(() => route.meta.layout ?? 'default');
const focusMode = computed(() => userConfig.value.focusMode);
const density = computed(() => userConfig.value.density);

function exitFocusMode() {
  setUserConfig('focusMode', false);
}

watch(
  () => route.fullPath,
  () => {
    closeMobileSidebar();
    closePipelineFeed();
  },
);

watch(focusMode, (enabled) => {
  if (enabled) {
    closeMobileSidebar();
    closePipelineFeed();
  }
});

onKeyStroke('Escape', () => {
  if (mobileSidebarOpen.value) {
    closeMobileSidebar();
  }
  if (pipelineFeedOpen.value) {
    closePipelineFeed();
  }
});

const { locale } = useI18n();
watch(
  locale,
  () => {
    document.documentElement.setAttribute('lang', locale.value);
  },
  { immediate: true },
);
</script>

<style scoped>
.app {
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

#scroll-component {
  scrollbar-gutter: stable;
}

.slide-right-enter-active,
.slide-right-leave-active {
  transition: all 0.3s ease;
}
.slide-right-enter-from,
.slide-right-leave-to {
  transform: translate(100%, 0);
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s ease;
}
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

.focus-exit-enter-active,
.focus-exit-leave-active {
  transition: all 0.2s ease;
}

.focus-exit-enter-from,
.focus-exit-leave-to {
  opacity: 0;
  transform: translateY(6px);
}
</style>
