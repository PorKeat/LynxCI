<template>
  <button
    id="repo-switcher-trigger"
    ref="triggerRef"
    type="button"
    class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 hover:border-int-wp-primary-400/30 hover:bg-wp-control-neutral-100/70 flex w-full items-center gap-2.5 rounded-xl border p-2.5 text-left transition-colors dark:border-white/10 dark:hover:bg-white/5"
    :class="{ 'ring-int-wp-primary-400/30 ring-1': isOpen }"
    :title="$t('workspace.switch_repository')"
    aria-haspopup="dialog"
    :aria-expanded="isOpen"
    aria-controls="repo-switcher-panel"
    @click="togglePanel"
  >
    <template v-if="currentRepo">
      <img
        v-if="currentRepo.avatar_url && !failedAvatars.has(currentRepo.id)"
        :src="currentRepo.avatar_url"
        alt=""
        class="h-8 w-8 shrink-0 rounded-lg object-cover"
        @error="markAvatarFailed(currentRepo.id)"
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
    <Icon
      name="chevron-down"
      class="text-wp-text-alt-100 h-4 w-4 shrink-0 transition-transform"
      :class="{ 'rotate-180': isOpen }"
    />
  </button>

  <Teleport to="body">
    <div
      v-if="isOpen"
      id="repo-switcher-panel"
      ref="panelRef"
      role="dialog"
      aria-modal="false"
      :aria-label="$t('workspace.switch_repository')"
      class="border-wp-background-400/70 bg-wp-background-100/95 dark:bg-wp-background-300/95 fixed z-[60] flex flex-col overflow-hidden rounded-xl border shadow-2xl backdrop-blur-xl dark:border-white/10"
      :style="panelStyle"
    >
      <div class="border-wp-background-400/50 border-b p-2 dark:border-white/5">
        <div
          class="border-wp-background-400/60 bg-wp-background-100/70 dark:bg-wp-background-200/50 flex items-center gap-2 rounded-lg border px-2.5 py-2 dark:border-white/10"
        >
          <Icon name="search" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
          <input
            ref="searchInput"
            v-model="query"
            type="text"
            class="text-wp-text-100 placeholder:text-wp-text-alt-100 min-w-0 flex-1 bg-transparent text-xs outline-none"
            :placeholder="$t('workspace.filter_repositories')"
            :aria-label="$t('workspace.filter_repositories')"
            @keydown.enter.prevent="selectFirst"
          />
        </div>
      </div>

      <div class="min-h-0 flex-1 overflow-y-auto p-1.5">
        <div v-if="loading && allRepos.length === 0" class="flex items-center justify-center py-8">
          <Icon name="spinner" class="text-wp-text-alt-100 h-5 w-5 animate-spin" />
        </div>

        <div
          v-else-if="allRepos.length === 0"
          class="text-wp-text-alt-100 flex flex-col items-center gap-2 px-4 py-8 text-center"
        >
          <span
            class="border-wp-background-400/60 bg-wp-background-100 text-wp-text-alt-100 flex h-9 w-9 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
          >
            <Icon name="repo" class="h-4 w-4" />
          </span>
          <span class="text-wp-text-100 text-xs font-medium">{{ $t('repositories.empty.title') }}</span>
          <span class="text-[11px] leading-relaxed">{{ $t('repositories.empty.desc') }}</span>
        </div>

        <div
          v-else-if="hasQuery && filteredRepos.length === 0"
          class="text-wp-text-alt-100 flex flex-col items-center gap-2 px-4 py-8 text-center"
        >
          <Icon name="search" class="h-5 w-5" />
          <span class="text-[11px] leading-relaxed">
            {{ $t('repositories.search.no_results', { query }) }}
          </span>
        </div>

        <template v-else>
          <div v-for="section in repoSections" :key="section.id">
            <div v-if="section.label" class="switcher-section">{{ section.label }}</div>
            <button
              v-for="repo in section.repos"
              :key="`${section.id}-${repo.id}`"
              type="button"
              class="repo-row"
              :class="{ 'repo-row-current': isCurrentRepo(repo) }"
              :aria-current="isCurrentRepo(repo) ? 'page' : undefined"
              @click="selectRepo(repo)"
            >
              <span class="repo-avatar">
                <img
                  v-if="repo.avatar_url && !failedAvatars.has(repo.id)"
                  :src="repo.avatar_url"
                  alt=""
                  class="h-full w-full object-cover"
                  loading="lazy"
                  @error="markAvatarFailed(repo.id)"
                />
                <Icon v-else name="repo" class="text-wp-text-alt-100 h-3.5 w-3.5" />
              </span>
              <span class="min-w-0 flex-1">
                <span class="text-wp-text-100 block truncate text-xs font-medium">{{ repo.name }}</span>
                <span class="text-wp-text-alt-100 block truncate text-[10px]">{{ repo.owner }}</span>
              </span>
              <span v-if="isCurrentRepo(repo)" class="bg-int-wp-primary-400 h-1.5 w-1.5 shrink-0 rounded-full" />
              <Icon v-else name="chevron-right" class="text-wp-text-alt-100 h-3.5 w-3.5 shrink-0" />
            </button>
          </div>
        </template>
      </div>

      <div class="border-wp-background-400/50 border-t p-1.5 dark:border-white/5">
        <template v-if="user">
          <router-link :to="{ name: 'repos' }" class="switcher-action" @click="closeAll">
            <Icon name="list-group" class="h-4 w-4 shrink-0" />
            <span class="flex-1">{{ $t('workspace.all_repositories') }}</span>
            <Icon name="chevron-right" class="text-wp-text-alt-100 h-3.5 w-3.5 shrink-0" />
          </router-link>
          <router-link :to="{ name: 'repo-add' }" class="switcher-action" @click="closeAll">
            <Icon name="plus" class="h-4 w-4 shrink-0" />
            <span class="flex-1">{{ $t('repo.add') }}</span>
            <Icon name="chevron-right" class="text-wp-text-alt-100 h-3.5 w-3.5 shrink-0" />
          </router-link>
          <router-link
            v-if="user.admin"
            :to="{ name: 'admin-settings-forges' }"
            class="switcher-action"
            @click="closeAll"
          >
            <Icon name="forge" class="h-4 w-4 shrink-0" />
            <span class="flex-1">
              {{ noForge ? $t('onboarding.connect_forge') : $t('workspace.manage_forges') }}
            </span>
            <Icon name="chevron-right" class="text-wp-text-alt-100 h-3.5 w-3.5 shrink-0" />
          </router-link>
        </template>
        <router-link v-else :to="{ name: 'login' }" class="switcher-action" @click="closeAll">
          <Icon name="user" class="h-4 w-4 shrink-0" />
          <span class="flex-1">{{ $t('login') }}</span>
          <Icon name="chevron-right" class="text-wp-text-alt-100 h-3.5 w-3.5 shrink-0" />
        </router-link>
      </div>
    </div>
  </Teleport>
</template>

<script lang="ts" setup>
import { onKeyStroke } from '@vueuse/core';
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import Icon from '~/components/atomic/Icon.vue';
import useApiClient from '~/compositions/useApiClient';
import useConfig from '~/compositions/useConfig';
import useMobileSidebar from '~/compositions/useMobileSidebar';
import useUserConfig from '~/compositions/useUserConfig';
import type { Forge, Repo } from '~/lib/api/types';
import { useRepoStore } from '~/store/repos';

const route = useRoute();
const router = useRouter();
const { t } = useI18n();
const apiClient = useApiClient();
const repoStore = useRepoStore();
const { user } = useConfig();
const { userConfig } = useUserConfig();
const { close: closeMobileSidebar } = useMobileSidebar();

const triggerRef = ref<HTMLButtonElement>();
const panelRef = ref<HTMLElement>();
const searchInput = ref<HTMLInputElement>();
const isOpen = ref(false);
const query = ref('');
const loading = ref(false);
const forges = ref<Forge[]>([]);
const forgesLoaded = ref(false);
const failedAvatars = ref(new Set<number>());
const position = ref({ top: 0, left: 0, width: 360, maxHeight: 480 });

const currentRepo = computed(() => {
  const raw = route.params.repoId;
  const id = Number.parseInt(Array.isArray(raw) ? raw[0] : (raw ?? ''), 10);
  return Number.isFinite(id) ? repoStore.repos.get(id) : undefined;
});
const pinnedIds = computed(() => userConfig.value.pinnedRepos ?? []);
const pinnedRepos = computed(() =>
  pinnedIds.value.map((id) => repoStore.repos.get(id)).filter((repo): repo is Repo => repo !== undefined),
);
const recentRepos = computed(() =>
  [...repoStore.ownedRepos]
    .filter((repo) => !pinnedIds.value.includes(repo.id))
    .sort((a, b) => (b.last_pipeline?.created ?? 0) - (a.last_pipeline?.created ?? 0))
    .slice(0, 5),
);
const allRepos = computed(() => repoStore.ownedRepos);
const hasQuery = computed(() => query.value.trim().length > 0);
const filteredRepos = computed(() => {
  const search = query.value.trim().toLowerCase();
  if (!search) {
    return [];
  }
  return repoStore.ownedRepos
    .filter((repo) => `${repo.owner}/${repo.name}`.toLowerCase().includes(search))
    .sort((a, b) => a.full_name.localeCompare(b.full_name));
});
const repoSections = computed(() => {
  if (hasQuery.value) {
    return filteredRepos.value.length > 0 ? [{ id: 'results', label: '', repos: filteredRepos.value }] : [];
  }
  return [
    { id: 'pinned', label: t('workspace.pinned'), repos: pinnedRepos.value },
    { id: 'recent', label: t('workspace.recent'), repos: recentRepos.value },
  ].filter((section) => section.repos.length > 0);
});
const noForge = computed(() => !!user?.admin && forgesLoaded.value && forges.value.length === 0);
const panelStyle = computed(() => ({
  top: `${position.value.top}px`,
  left: `${position.value.left}px`,
  width: `${position.value.width}px`,
  maxHeight: `${position.value.maxHeight}px`,
}));

function updatePosition() {
  const rect = triggerRef.value?.getBoundingClientRect();
  if (!rect) {
    return;
  }
  const margin = 12;
  const width = Math.min(360, window.innerWidth - margin * 2);
  const left = Math.min(Math.max(margin, rect.left), window.innerWidth - width - margin);
  const top = rect.bottom + 8;
  const maxHeight = Math.max(200, window.innerHeight - top - margin);
  position.value = { top, left, width, maxHeight };
}

async function openPanel() {
  updatePosition();
  query.value = '';
  isOpen.value = true;
  await nextTick();
  updatePosition();
  searchInput.value?.focus();
  void ensureData();
}

function closePanel() {
  isOpen.value = false;
  query.value = '';
}

function togglePanel() {
  if (isOpen.value) {
    closePanel();
    return;
  }
  void openPanel();
}

function closeAll() {
  closePanel();
  closeMobileSidebar();
}

function selectRepo(repo: Repo) {
  closeAll();
  void router.push({ name: 'repo', params: { repoId: repo.id } });
}

function selectFirst() {
  const repo = repoSections.value[0]?.repos[0];
  if (repo) {
    selectRepo(repo);
  }
}

function isCurrentRepo(repo: Repo) {
  return currentRepo.value?.id === repo.id;
}

function initial(name?: string) {
  return (name ?? '?').charAt(0).toUpperCase();
}

function markAvatarFailed(id: number) {
  failedAvatars.value = new Set(failedAvatars.value).add(id);
}

async function ensureData() {
  if (!user || loading.value) {
    return;
  }
  loading.value = true;
  try {
    if (repoStore.ownedRepoIds.length === 0) {
      await repoStore.loadRepos();
    }
    if (user.admin && !forgesLoaded.value) {
      const forgeList = await apiClient.getForges();
      forges.value = forgeList ?? [];
      forgesLoaded.value = true;
    }
  } catch {
    // Keep the panel usable with whatever data is already available.
  } finally {
    loading.value = false;
  }
}

function handlePointerDown(event: PointerEvent) {
  if (!isOpen.value || !(event.target instanceof Node)) {
    return;
  }
  if (triggerRef.value?.contains(event.target) || panelRef.value?.contains(event.target)) {
    return;
  }
  closePanel();
}

function handleViewportChange() {
  if (isOpen.value) {
    updatePosition();
  }
}

onKeyStroke('Escape', () => {
  if (!isOpen.value) {
    return;
  }
  closePanel();
  triggerRef.value?.focus();
});

watch(
  () => route.fullPath,
  () => {
    if (isOpen.value) {
      closePanel();
    }
  },
);

onMounted(() => {
  document.addEventListener('pointerdown', handlePointerDown);
  window.addEventListener('resize', handleViewportChange);
  window.addEventListener('scroll', handleViewportChange, true);
});

onBeforeUnmount(() => {
  document.removeEventListener('pointerdown', handlePointerDown);
  window.removeEventListener('resize', handleViewportChange);
  window.removeEventListener('scroll', handleViewportChange, true);
});
</script>

<style scoped>
@reference '~/tailwind.css';

.repo-row {
  @apply text-wp-text-100 hover:bg-wp-control-neutral-100/70 flex w-full items-center gap-2.5 rounded-lg px-2 py-1.5 text-left transition-colors dark:hover:bg-white/5;
}

.repo-row-current {
  @apply bg-int-wp-primary-400/10;
}

.repo-row-current:hover {
  @apply bg-int-wp-primary-400/15;
}

.repo-avatar {
  @apply border-wp-background-400/60 bg-wp-background-100 flex h-6 w-6 shrink-0 items-center justify-center overflow-hidden rounded-md border dark:border-white/10 dark:bg-white/5;
}

.switcher-section {
  @apply text-wp-text-alt-100 px-2 pt-2 pb-1 text-[10px] font-semibold tracking-wider uppercase;
}

.switcher-action {
  @apply text-wp-text-alt-100 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 flex items-center gap-2 rounded-lg px-2.5 py-2 text-xs font-medium transition-colors dark:hover:bg-white/5;
}
</style>
