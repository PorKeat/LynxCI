<template>
  <aside
    id="workspace-sidebar"
    :inert="!isDesktop && !mobileOpen"
    class="border-wp-background-400/60 bg-wp-background-100/95 dark:bg-wp-background-300/95 fixed inset-y-0 left-0 z-50 flex w-72 max-w-[85vw] shrink-0 flex-col border-r shadow-2xl backdrop-blur-xl transition-transform duration-200 ease-out lg:static lg:z-auto lg:w-64 lg:translate-x-0 lg:shadow-none dark:border-white/5"
    :class="mobileOpen ? 'translate-x-0' : '-translate-x-full lg:translate-x-0'"
  >
    <div
      class="border-wp-background-400/60 flex items-center justify-between border-b px-3 py-2 lg:hidden dark:border-white/5"
    >
      <span class="text-wp-text-alt-100 text-[10px] font-semibold tracking-wider uppercase">
        {{ $t('workspace.menu') }}
      </span>
      <button
        type="button"
        class="text-wp-text-alt-100 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 flex h-8 w-8 items-center justify-center rounded-lg transition-colors dark:hover:bg-white/10"
        :title="$t('close')"
        :aria-label="$t('close')"
        @click="closeMobileSidebar"
      >
        <Icon name="close" class="h-4 w-4" />
      </button>
    </div>

    <div class="flex min-h-0 flex-1 flex-col gap-4 overflow-y-auto p-3">
      <template v-if="settingsContext">
        <button
          type="button"
          class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 hover:border-int-wp-primary-400/30 hover:bg-wp-control-neutral-100/70 flex w-full items-center gap-2.5 rounded-xl border p-2.5 text-left transition-colors dark:border-white/10 dark:hover:bg-white/5"
          :title="settingsContext.title"
          @click="leaveSettings"
        >
          <span
            class="bg-int-wp-primary-400/10 text-int-wp-primary-400 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg"
          >
            <Icon name="back" class="h-4 w-4" />
          </span>
          <span class="min-w-0 flex-1">
            <span class="text-wp-text-alt-100 block text-[10px]">{{ $t('back') }}</span>
            <span class="text-wp-text-100 block truncate text-sm font-semibold">{{ settingsContext.title }}</span>
          </span>
        </button>

        <nav class="flex flex-col gap-1">
          <router-link
            v-for="section in settingsContext.items"
            :key="section.name"
            :to="section.to"
            class="sidebar-link"
            :class="{ 'sidebar-link-active': isSettingsItemActive(section) }"
          >
            <Icon :name="section.icon" class="h-4 w-4 shrink-0" />
            <span class="min-w-0 flex-1 truncate">{{ section.title }}</span>
          </router-link>
        </nav>
      </template>

      <template v-else>
        <button
          type="button"
          class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 hover:border-int-wp-primary-400/30 hover:bg-wp-control-neutral-100/70 flex w-full items-center gap-2.5 rounded-xl border p-2.5 text-left transition-colors dark:border-white/10 dark:hover:bg-white/5"
          @click="openRepositoryPalette"
        >
          <template v-if="currentRepo">
            <img
              v-if="currentRepo.avatar_url"
              :src="currentRepo.avatar_url"
              alt=""
              class="h-8 w-8 shrink-0 rounded-lg object-cover"
            />
            <span
              v-else
              class="bg-int-wp-primary-400/10 text-int-wp-primary-400 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg text-xs font-semibold"
            >
              {{ initial(currentRepo.name) }}
            </span>
            <span class="min-w-0 flex-1">
              <span class="text-wp-text-alt-100 block truncate text-[10px]">{{ currentRepo.owner }}</span>
              <span class="text-wp-text-100 block truncate text-sm font-semibold">{{ currentRepo.name }}</span>
            </span>
          </template>
          <template v-else>
            <span
              class="bg-int-wp-primary-400/10 text-int-wp-primary-400 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg"
            >
              <Icon name="repo" class="h-4 w-4" />
            </span>
            <span class="min-w-0 flex-1">
              <span class="text-wp-text-alt-100 block text-[10px]">{{ $t('workspace.label') }}</span>
              <span class="text-wp-text-100 block truncate text-sm font-semibold">
                {{ $t('workspace.switch_repository') }}
              </span>
            </span>
          </template>
          <Icon name="chevron-down" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
        </button>

        <nav class="flex flex-col gap-1">
          <router-link :to="{ name: 'repos' }" class="sidebar-link" :class="{ 'sidebar-link-active': isReposActive }">
            <Icon name="list-group" class="h-4 w-4 shrink-0" />
            <span class="min-w-0 flex-1 truncate">{{ $t('repositories.title') }}</span>
          </router-link>
          <button
            type="button"
            class="sidebar-link"
            :class="{ 'sidebar-link-active': feedOpen }"
            @click="toggleFeedFromSidebar"
          >
            <Icon name="pulse" class="h-4 w-4 shrink-0" />
            <span class="min-w-0 flex-1 truncate">{{ $t('pipeline_feed') }}</span>
            <span
              v-if="activePipelines.length > 0"
              class="bg-int-wp-primary-400/15 text-int-wp-primary-400 rounded-full px-1.5 py-0.5 text-[10px] font-semibold"
            >
              {{ activePipelines.length }}
            </span>
          </button>
          <div class="sidebar-section mt-2">{{ $t('settings') }}</div>
          <router-link
            v-if="user?.admin"
            :to="{ name: 'admin-settings' }"
            class="sidebar-link"
            :class="{ 'sidebar-link-active': isAdminActive }"
          >
            <Icon name="settings" class="h-4 w-4 shrink-0" />
            <span class="min-w-0 flex-1 truncate">{{ $t('admin.settings.settings') }}</span>
          </router-link>
          <router-link :to="{ name: 'user' }" class="sidebar-link" :class="{ 'sidebar-link-active': isUserActive }">
            <Icon name="user" class="h-4 w-4 shrink-0" />
            <span class="min-w-0 flex-1 truncate">{{ $t('user.settings.settings') }}</span>
          </router-link>
        </nav>

        <div v-if="pinnedRepos.length > 0" class="flex flex-col gap-1">
          <div class="sidebar-section">{{ $t('workspace.pinned') }}</div>
          <div
            v-for="repo in pinnedRepos"
            :key="repo.id"
            class="group hover:bg-wp-control-neutral-100/70 flex items-center gap-1 rounded-lg px-1 py-0.5 dark:hover:bg-white/5"
          >
            <router-link
              :to="{ name: 'repo', params: { repoId: repo.id } }"
              class="flex min-w-0 flex-1 items-center gap-2 rounded-md px-1.5 py-1"
            >
              <img v-if="repo.avatar_url" :src="repo.avatar_url" alt="" class="h-5 w-5 shrink-0 rounded object-cover" />
              <Icon v-else name="repo" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
              <span class="text-wp-text-100 truncate text-xs font-medium">{{ repo.name }}</span>
            </router-link>
            <button
              type="button"
              class="text-wp-text-alt-100 hover:text-int-wp-primary-400 flex h-6 w-6 shrink-0 items-center justify-center rounded-md"
              :title="$t('workspace.unpin_repository')"
              @click="togglePin(repo.id)"
            >
              <Icon name="pin" class="h-3.5 w-3.5" />
            </button>
          </div>
        </div>

        <div v-if="recentRepos.length > 0" class="flex flex-col gap-1">
          <div class="sidebar-section">{{ $t('workspace.recent') }}</div>
          <div
            v-for="repo in recentRepos"
            :key="repo.id"
            class="group hover:bg-wp-control-neutral-100/70 flex items-center gap-1 rounded-lg px-1 py-0.5 dark:hover:bg-white/5"
          >
            <router-link
              :to="{ name: 'repo', params: { repoId: repo.id } }"
              class="flex min-w-0 flex-1 items-center gap-2 rounded-md px-1.5 py-1"
            >
              <img v-if="repo.avatar_url" :src="repo.avatar_url" alt="" class="h-5 w-5 shrink-0 rounded object-cover" />
              <Icon v-else name="repo" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
              <span class="text-wp-text-alt-100 truncate text-xs">{{ repo.name }}</span>
            </router-link>
            <button
              type="button"
              class="text-wp-text-alt-100 hover:text-int-wp-primary-400 flex h-6 w-6 shrink-0 items-center justify-center rounded-md opacity-0 transition-opacity group-hover:opacity-100"
              :title="$t('workspace.pin_repository')"
              @click="togglePin(repo.id)"
            >
              <Icon name="pin" class="h-3.5 w-3.5" />
            </button>
          </div>
        </div>
      </template>
    </div>

    <div class="border-wp-background-400/60 flex flex-col gap-1 border-t p-2 dark:border-white/5">
      <button
        type="button"
        class="sidebar-footer"
        :title="focusMode ? $t('workspace.exit_focus_mode') : $t('workspace.focus_mode')"
        @click="toggleFocus"
      >
        <Icon :name="focusMode ? 'exit-fullscreen' : 'fullscreen'" class="h-4 w-4 shrink-0" />
        <span class="truncate">{{ focusMode ? $t('workspace.exit_focus_mode') : $t('workspace.focus_mode') }}</span>
      </button>
      <button
        type="button"
        class="sidebar-footer"
        :title="density === 'compact' ? $t('workspace.comfortable_mode') : $t('workspace.compact_mode')"
        @click="toggleDensity"
      >
        <Icon name="list" class="h-4 w-4 shrink-0" />
        <span class="truncate">
          {{ density === 'compact' ? $t('workspace.comfortable_mode') : $t('workspace.compact_mode') }}
        </span>
      </button>
      <div class="border-wp-background-400/50 mt-1 flex flex-col gap-1 border-t pt-1 dark:border-white/5">
        <router-link :to="{ name: 'about' }" class="sidebar-footer" @click="closeMobileSidebar">
          <Icon name="info" class="h-4 w-4 shrink-0" />
          <span class="flex-1">{{ $t('about.title') }}</span>
          <Icon name="chevron-right" class="h-3.5 w-3.5 shrink-0" />
        </router-link>
        <div class="flex items-center gap-1">
          <a
            href="https://lynx-ci.org/"
            target="_blank"
            rel="noopener noreferrer"
            class="sidebar-footer flex-1"
            @click="closeMobileSidebar"
          >
            <Icon name="question" class="h-4 w-4 shrink-0" />
            <span>{{ $t('docs') }}</span>
          </a>
          <a
            v-if="enableSwagger"
            :href="`${rootPath}/swagger/index.html`"
            target="_blank"
            rel="noopener noreferrer"
            class="sidebar-footer flex-1"
            @click="closeMobileSidebar"
          >
            <Icon name="console" class="h-4 w-4 shrink-0" />
            <span>{{ $t('api') }}</span>
          </a>
        </div>
      </div>
    </div>
  </aside>
</template>

<script lang="ts" setup>
import { useMediaQuery } from '@vueuse/core';
import { computed, onMounted } from 'vue';
import { useRoute } from 'vue-router';

import Icon from '~/components/atomic/Icon.vue';
import useCommandPalette from '~/compositions/useCommandPalette';
import useConfig from '~/compositions/useConfig';
import useContextSidebar from '~/compositions/useContextSidebar';
import type { ContextSidebarItem } from '~/compositions/useContextSidebar';
import useMobileSidebar from '~/compositions/useMobileSidebar';
import usePipelineFeed from '~/compositions/usePipelineFeed';
import useUserConfig from '~/compositions/useUserConfig';
import { useRepoStore } from '~/store/repos';

const route = useRoute();
const repoStore = useRepoStore();
const pipelineFeed = usePipelineFeed();
const { user, enableSwagger, rootPath } = useConfig();
const { userConfig, setUserConfig } = useUserConfig();
const { open: openPalette } = useCommandPalette();
const { context: settingsContext } = useContextSidebar();
const { isOpen: mobileOpen, close: closeMobileSidebar } = useMobileSidebar();
const { activePipelines, isOpen: feedOpen, toggle: toggleFeed, load: loadFeed } = pipelineFeed;
const isDesktop = useMediaQuery('(min-width: 1024px)');

const pinnedIds = computed(() => userConfig.value.pinnedRepos ?? []);
const currentRepo = computed(() => {
  const raw = route.params.repoId;
  const id = Number.parseInt(Array.isArray(raw) ? raw[0] : (raw ?? ''), 10);
  return Number.isFinite(id) ? repoStore.repos.get(id) : undefined;
});
const pinnedRepos = computed(() =>
  pinnedIds.value
    .map((id) => repoStore.repos.get(id))
    .filter((repo): repo is NonNullable<typeof repo> => repo !== undefined),
);
const recentRepos = computed(() =>
  [...repoStore.ownedRepos]
    .filter((repo) => !pinnedIds.value.includes(repo.id))
    .sort((a, b) => (b.last_pipeline?.created ?? 0) - (a.last_pipeline?.created ?? 0))
    .slice(0, 5),
);
const isReposActive = computed(() => route.path.startsWith('/repos'));
const isAdminActive = computed(() => route.path.startsWith('/admin'));
const isUserActive = computed(() => route.path.startsWith('/user'));
const focusMode = computed(() => userConfig.value.focusMode);
const density = computed(() => userConfig.value.density);

function isSettingsItemActive(item: ContextSidebarItem) {
  return (item.match ?? [item.name]).includes(String(route.name));
}

function leaveSettings() {
  void settingsContext.value?.goBack();
}

function openRepositoryPalette() {
  closeMobileSidebar();
  openPalette();
}

function toggleFeedFromSidebar() {
  toggleFeed();
  closeMobileSidebar();
}

function togglePin(repoId: number) {
  const ids = pinnedIds.value;
  setUserConfig('pinnedRepos', ids.includes(repoId) ? ids.filter((id) => id !== repoId) : [...ids, repoId]);
}

function toggleFocus() {
  setUserConfig('focusMode', !focusMode.value);
}

function toggleDensity() {
  setUserConfig('density', density.value === 'compact' ? 'comfortable' : 'compact');
}

function initial(name?: string) {
  return (name ?? '?').charAt(0).toUpperCase();
}

onMounted(async () => {
  if (!user) {
    return;
  }
  try {
    await loadFeed();
  } catch {
    // The sidebar remains usable when the feed cannot be loaded.
  }
});
</script>

<style scoped>
@reference '~/tailwind.css';

.sidebar-link {
  @apply text-wp-text-alt-100 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 relative flex items-center gap-2 rounded-lg px-2.5 py-2 text-sm font-medium transition-colors dark:hover:bg-white/5;
}

.sidebar-link-active {
  @apply bg-int-wp-primary-400/10 text-wp-text-100;
}

.sidebar-link-active:hover {
  @apply bg-int-wp-primary-400/15;
}

.sidebar-link-active::before {
  content: '';
  @apply bg-int-wp-primary-400 absolute top-1/2 left-0 h-5 w-0.5 -translate-y-1/2 rounded-full;
}

.sidebar-link-active :deep(svg) {
  @apply text-int-wp-primary-400;
}

.sidebar-section {
  @apply text-wp-text-alt-100 px-2.5 pt-1 pb-1 text-[10px] font-semibold tracking-wider uppercase;
}

.sidebar-footer {
  @apply text-wp-text-alt-100 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 flex items-center gap-2 rounded-lg px-2.5 py-1.5 text-[11px] transition-colors dark:hover:bg-white/5;
}
</style>
