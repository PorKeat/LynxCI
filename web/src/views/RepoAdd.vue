<template>
  <Scaffold v-model:search="search" :go-back="goBack">
    <template #title>
      <span class="whitespace-nowrap">{{ $t('repo.add') }}</span>
    </template>

    <div class="relative">
      <div
        class="bg-int-wp-primary-400/10 pointer-events-none absolute -top-24 left-1/2 h-56 w-[40rem] -translate-x-1/2 rounded-full blur-3xl"
      />

      <div class="relative flex flex-col gap-4">
        <div class="flex flex-col gap-1 sm:flex-row sm:items-end sm:justify-between">
          <p class="text-wp-text-alt-100 text-sm">{{ $t('repo.add_desc') }}</p>
          <span v-if="repos && repos.length > 0" class="text-wp-text-alt-100 text-xs">
            {{ $t('repo.enable.summary', { enabled: enabledCount, total: repos.length }) }}
          </span>
        </div>

        <div v-if="loading" class="flex justify-center py-16">
          <Icon name="spinner" class="text-wp-text-alt-100 h-8 w-8 animate-spin" />
        </div>

        <template v-else-if="repos !== undefined">
          <div v-if="repos.length === 0" class="empty-panel">
            <span class="empty-icon">
              <Icon name="repo" class="h-7 w-7" />
            </span>
            <h2 class="text-wp-text-100 text-lg font-semibold">{{ $t('repo.add_empty.title') }}</h2>
            <p class="text-wp-text-alt-100 mx-auto mt-1 max-w-md text-sm">{{ $t('repo.add_empty.desc') }}</p>
          </div>

          <div v-else-if="filteredRepos.length === 0" class="empty-panel">
            <span class="empty-icon">
              <Icon name="search" class="h-7 w-7" />
            </span>
            <h2 class="text-wp-text-100 text-lg font-semibold">
              {{ $t('repo.add_no_match', { query: search }) }}
            </h2>
            <div class="mt-4 flex justify-center">
              <Button color="glass" :text="$t('repositories.search.clear')" @click="search = ''" />
            </div>
          </div>

          <div v-else class="flex flex-col gap-3">
            <template v-for="repo in filteredRepos" :key="repo.forge_remote_id">
              <!-- A stale LynxCI record blocks activation of the new forge repo -->
              <div v-if="repo.has_forge_name_conflict" class="flex flex-col gap-2">
                <ListItem :class="warningRowClass">
                  <span class="repo-avatar">
                    <img
                      v-if="repo.avatar_url && !failedAvatars.has(repo.forge_remote_id)"
                      :src="repo.avatar_url"
                      alt=""
                      class="h-full w-full object-cover"
                      loading="lazy"
                      @error="markAvatarFailed(repo.forge_remote_id)"
                    />
                    <Icon v-else name="repo" class="text-wp-text-alt-100 h-5 w-5" />
                  </span>
                  <div class="min-w-0 flex-1">
                    <div class="flex min-w-0 flex-wrap items-center gap-x-2 gap-y-1">
                      <span class="text-wp-text-100 truncate text-sm font-medium">{{ repo.full_name }}</span>
                      <span class="status-pill" :class="statusPillClass(repo)">
                        <span class="status-dot" :class="statusDotClass(repo)" />
                        {{ statusLabel(repo) }}
                      </span>
                    </div>
                    <div class="text-wp-text-alt-100 mt-0.5 text-xs">{{ $t('repo.enable.new_forge_repo') }}</div>
                  </div>
                  <Button
                    color="glass"
                    :text="$t('repo.enable.conflict')"
                    :title="$t('repo.enable.conflict_desc')"
                    disabled
                  />
                </ListItem>

                <ListItem
                  :to="{ name: 'repo', params: { repoId: repo.id } }"
                  :class="warningRowClass"
                  class="hover:border-int-wp-primary-400/30!"
                >
                  <span class="repo-avatar">
                    <img
                      v-if="repo.avatar_url && !failedAvatars.has(repo.forge_remote_id)"
                      :src="repo.avatar_url"
                      alt=""
                      class="h-full w-full object-cover"
                      loading="lazy"
                      @error="markAvatarFailed(repo.forge_remote_id)"
                    />
                    <Icon v-else name="repo" class="text-wp-text-alt-100 h-5 w-5" />
                  </span>
                  <div class="min-w-0 flex-1">
                    <div class="flex min-w-0 flex-wrap items-center gap-x-2 gap-y-1">
                      <span class="text-wp-text-100 truncate text-sm font-medium">{{ repo.full_name }}</span>
                      <span class="status-pill" :class="neutralPillClass">
                        <span class="status-dot bg-wp-state-neutral-100" />
                        {{ $t('repo.enable.disabled') }}
                      </span>
                    </div>
                    <div class="text-wp-text-alt-100 mt-0.5 text-xs">{{ $t('repo.enable.stale_wp_repo') }}</div>
                  </div>
                  <div @click.prevent.stop>
                    <Button
                      color="glass"
                      start-icon="toolbox"
                      :text="$t('repo.settings.actions.actions')"
                      :to="{ name: 'repo-settings-actions', params: { repoId: repo.id } }"
                    />
                  </div>
                </ListItem>
              </div>

              <!-- The forge repository disappeared -->
              <ListItem
                v-else-if="repo.has_no_forge_repo"
                :to="{ name: 'repo', params: { repoId: repo.id } }"
                :class="clickableRowClass"
              >
                <span class="repo-avatar">
                  <img
                    v-if="repo.avatar_url && !failedAvatars.has(repo.forge_remote_id)"
                    :src="repo.avatar_url"
                    alt=""
                    class="h-full w-full object-cover"
                    loading="lazy"
                    @error="markAvatarFailed(repo.forge_remote_id)"
                  />
                  <Icon v-else name="repo" class="text-wp-text-alt-100 h-5 w-5" />
                </span>
                <div class="min-w-0 flex-1">
                  <div class="flex min-w-0 flex-wrap items-center gap-x-2 gap-y-1">
                    <span class="text-wp-text-100 truncate text-sm font-medium">{{ repo.full_name }}</span>
                    <span class="status-pill" :class="statusPillClass(repo)">
                      <span class="status-dot" :class="statusDotClass(repo)" />
                      {{ statusLabel(repo) }}
                    </span>
                  </div>
                  <div class="text-wp-text-alt-100 mt-0.5 flex items-center gap-1 text-xs">
                    <Icon name="branch" class="h-3.5 w-3.5" />
                    <span class="truncate">{{ repo.default_branch }}</span>
                  </div>
                </div>
                <Icon name="chevron-right" class="text-wp-text-alt-100 h-5 w-5 shrink-0" />
              </ListItem>

              <!-- Already enabled -->
              <ListItem
                v-else-if="repo.active"
                :to="{ name: 'repo', params: { repoId: repo.id } }"
                :class="clickableRowClass"
              >
                <span class="repo-avatar">
                  <img
                    v-if="repo.avatar_url && !failedAvatars.has(repo.forge_remote_id)"
                    :src="repo.avatar_url"
                    alt=""
                    class="h-full w-full object-cover"
                    loading="lazy"
                    @error="markAvatarFailed(repo.forge_remote_id)"
                  />
                  <Icon v-else name="repo" class="text-wp-text-alt-100 h-5 w-5" />
                </span>
                <div class="min-w-0 flex-1">
                  <div class="flex min-w-0 flex-wrap items-center gap-x-2 gap-y-1">
                    <span class="text-wp-text-100 truncate text-sm font-medium">{{ repo.full_name }}</span>
                    <span class="status-pill" :class="statusPillClass(repo)">
                      <span class="status-dot" :class="statusDotClass(repo)" />
                      {{ statusLabel(repo) }}
                    </span>
                  </div>
                  <div class="text-wp-text-alt-100 mt-0.5 flex items-center gap-1 text-xs">
                    <Icon name="branch" class="h-3.5 w-3.5" />
                    <span class="truncate">{{ repo.default_branch }}</span>
                  </div>
                </div>
                <Icon name="chevron-right" class="text-wp-text-alt-100 h-5 w-5 shrink-0" />
              </ListItem>

              <!-- Available to enable -->
              <ListItem v-else :class="rowClass">
                <span class="repo-avatar">
                  <img
                    v-if="repo.avatar_url && !failedAvatars.has(repo.forge_remote_id)"
                    :src="repo.avatar_url"
                    alt=""
                    class="h-full w-full object-cover"
                    loading="lazy"
                    @error="markAvatarFailed(repo.forge_remote_id)"
                  />
                  <Icon v-else name="repo" class="text-wp-text-alt-100 h-5 w-5" />
                </span>
                <div class="min-w-0 flex-1">
                  <div class="flex min-w-0 flex-wrap items-center gap-x-2 gap-y-1">
                    <span class="text-wp-text-100 truncate text-sm font-medium">{{ repo.full_name }}</span>
                    <span class="status-pill" :class="neutralPillClass">
                      <span class="status-dot bg-wp-state-neutral-100" />
                      {{ $t('repo.enable.disabled') }}
                    </span>
                  </div>
                  <div class="text-wp-text-alt-100 mt-0.5 flex items-center gap-1 text-xs">
                    <Icon name="branch" class="h-3.5 w-3.5" />
                    <span class="truncate">{{ repo.default_branch }}</span>
                  </div>
                </div>
                <Button
                  color="primary"
                  :text="$t('repo.enable.enable')"
                  :is-loading="isActivatingRepo && repoToActivate?.forge_remote_id === repo.forge_remote_id"
                  @click="activateRepo(repo)"
                />
              </ListItem>
            </template>
          </div>
        </template>
      </div>
    </div>
  </Scaffold>
</template>

<script lang="ts" setup>
import { computed, onMounted, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import ListItem from '~/components/atomic/ListItem.vue';
import Scaffold from '~/components/layout/scaffold/Scaffold.vue';
import useApiClient from '~/compositions/useApiClient';
import { useAsyncAction } from '~/compositions/useAsyncAction';
import useNotifications from '~/compositions/useNotifications';
import { useRepoSearch } from '~/compositions/useRepoSearch';
import { useRouteBack } from '~/compositions/useRouteBack';
import { useWPTitle } from '~/compositions/useWPTitle';
import type { Repo } from '~/lib/api/types';

const router = useRouter();
const apiClient = useApiClient();
const notifications = useNotifications();
const repos = ref<Repo[]>();
const repoToActivate = ref<Repo>();
const search = ref('');
const i18n = useI18n();
const loading = ref(false);
const failedAvatars = ref(new Set<string>());

const { searchedRepos } = useRepoSearch(repos, search);
const filteredRepos = computed(() => searchedRepos.value ?? []);

const enabledCount = computed(() => repos.value?.filter((repo) => repo.active).length ?? 0);

const rowClass =
  'border-wp-background-400/70! bg-wp-background-200/60! dark:border-white/10! dark:bg-wp-background-200/50! items-center rounded-xl! p-4! backdrop-blur transition-colors';
const clickableRowClass = `${rowClass} hover:border-int-wp-primary-400/40! hover:bg-wp-control-neutral-100/60! dark:hover:bg-wp-control-neutral-200/60!`;
const warningRowClass =
  'border-wp-state-warn-100/30! bg-wp-state-warn-100/5! items-center rounded-xl! p-4! transition-colors';
const neutralPillClass =
  'border-wp-control-neutral-300/60 bg-wp-control-neutral-100/60 text-wp-text-alt-100 dark:border-white/10 dark:bg-white/5';

function markAvatarFailed(id: string) {
  failedAvatars.value = new Set(failedAvatars.value).add(id);
}

function statusLabel(repo: Repo): string {
  if (repo.has_forge_name_conflict) return i18n.t('repo.enable.conflict');
  if (repo.has_no_forge_repo) return i18n.t('repo.enable.forge_repo_missing');
  return repo.active ? i18n.t('repo.enable.enabled') : i18n.t('repo.enable.disabled');
}

function statusTone(repo: Repo): 'ok' | 'warn' | 'neutral' {
  if (repo.has_forge_name_conflict || repo.has_no_forge_repo) return 'warn';
  return repo.active ? 'ok' : 'neutral';
}

function statusPillClass(repo: Repo): string {
  switch (statusTone(repo)) {
    case 'ok':
      return 'border-wp-state-ok-100/30 bg-wp-state-ok-100/10 text-wp-state-ok-100';
    case 'warn':
      return 'border-wp-state-warn-100/30 bg-wp-state-warn-100/10 text-wp-state-warn-100';
    default:
      return neutralPillClass;
  }
}

function statusDotClass(repo: Repo): string {
  switch (statusTone(repo)) {
    case 'ok':
      return 'bg-wp-state-ok-100';
    case 'warn':
      return 'bg-wp-state-warn-100';
    default:
      return 'bg-wp-state-neutral-100';
  }
}

onMounted(async () => {
  loading.value = true;
  repos.value = await apiClient.getRepoList({ all: true });
  loading.value = false;
});

const { doSubmit: activateRepo, isLoading: isActivatingRepo } = useAsyncAction(async (repo: Repo) => {
  repoToActivate.value = repo;
  const _repo = await apiClient.activateRepo(repo.forge_remote_id);
  notifications.notify({ title: i18n.t('repo.enable.success'), type: 'success' });
  repoToActivate.value = undefined;
  await router.push({ name: 'repo', params: { repoId: _repo.id } });
});

const goBack = useRouteBack({ name: 'repos' });

useWPTitle(computed(() => [i18n.t('repo.add')]));
</script>

<style scoped>
@reference '~/tailwind.css';

.repo-avatar {
  @apply border-wp-background-400/60 bg-wp-background-100 flex h-10 w-10 shrink-0 items-center justify-center overflow-hidden rounded-lg border dark:border-white/10 dark:bg-white/5;
}

.status-pill {
  @apply inline-flex items-center gap-1.5 rounded-full border px-2 py-0.5 text-[10px] font-medium;
}

.status-dot {
  @apply h-1.5 w-1.5 rounded-full;
}

.empty-panel {
  @apply border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 rounded-2xl border p-10 text-center dark:border-white/10;
}

.empty-icon {
  @apply border-wp-background-400/60 bg-wp-background-100 text-wp-text-alt-100 mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-2xl border dark:border-white/10 dark:bg-white/5;
}
</style>
