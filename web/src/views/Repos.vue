<template>
  <Scaffold v-model:search="search">
    <template #title>
      <span class="flex items-center gap-2">
        {{ $t('repositories.title') }}
        <span
          v-if="repos.length > 0"
          class="border-wp-control-neutral-300/60 bg-wp-control-neutral-100/60 text-wp-text-alt-100 rounded-full border px-2 py-0.5 text-xs font-medium"
        >
          {{ repos.length }}
        </span>
      </span>
    </template>

    <template #headerActions>
      <Button color="primary" :to="{ name: 'repo-add' }" start-icon="plus" :text="$t('repo.add')" class="h-9" />
      <Button
        color="glass"
        start-icon="refresh"
        :text="$t('repositories.refresh')"
        :is-loading="isRefreshing"
        class="h-9"
        @click="refreshRepositories"
      />
    </template>

    <div class="relative">
      <div
        class="bg-int-wp-primary-400/10 pointer-events-none absolute -top-24 left-1/2 h-56 w-[40rem] -translate-x-1/2 rounded-full blur-3xl"
      />

      <div class="relative flex flex-col gap-8">
        <div v-if="loading" class="grid grid-cols-1 gap-3 sm:grid-cols-3" aria-hidden="true">
          <div
            v-for="i in 3"
            :key="i"
            class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 animate-pulse rounded-xl border p-4 backdrop-blur dark:border-white/10"
          >
            <div class="flex items-center justify-between">
              <span class="bg-wp-control-neutral-200/70 h-3 w-24 rounded-full dark:bg-white/10" />
              <span class="bg-wp-control-neutral-200/70 h-2 w-2 rounded-full dark:bg-white/10" />
            </div>
            <div class="bg-wp-control-neutral-200/70 mt-3 h-7 w-12 rounded-full dark:bg-white/10" />
          </div>
        </div>

        <div v-else-if="repos.length > 0" class="grid grid-cols-1 gap-3 sm:grid-cols-3">
          <div
            class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 rounded-xl border p-4 backdrop-blur dark:border-white/10"
          >
            <div class="flex items-center justify-between">
              <span class="text-wp-text-alt-100 text-[11px] font-semibold tracking-wider uppercase">
                {{ $t('repositories.stats.repositories') }}
              </span>
              <span class="bg-int-wp-primary-400 h-2 w-2 rounded-full" />
            </div>
            <div class="text-wp-text-100 mt-2 text-2xl font-semibold">{{ repos.length }}</div>
          </div>

          <div
            class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 rounded-xl border p-4 backdrop-blur dark:border-white/10"
          >
            <div class="flex items-center justify-between">
              <span class="text-wp-text-alt-100 text-[11px] font-semibold tracking-wider uppercase">
                {{ $t('repositories.stats.active') }}
              </span>
              <span class="bg-wp-state-ok-100 h-2 w-2 rounded-full" />
            </div>
            <div class="text-wp-text-100 mt-2 text-2xl font-semibold">{{ activePipelines }}</div>
          </div>

          <div
            class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 rounded-xl border p-4 backdrop-blur dark:border-white/10"
          >
            <div class="flex items-center justify-between">
              <span class="text-wp-text-alt-100 text-[11px] font-semibold tracking-wider uppercase">
                {{ $t('repositories.stats.attention') }}
              </span>
              <span class="bg-wp-error-100 h-2 w-2 rounded-full" />
            </div>
            <div class="text-wp-text-100 mt-2 text-2xl font-semibold">{{ attentionPipelines }}</div>
          </div>
        </div>

        <Transition name="fade" mode="out-in">
          <div v-if="loading" class="grid grid-cols-1 gap-4 md:grid-cols-2" aria-hidden="true">
            <div
              v-for="i in 4"
              :key="i"
              class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 animate-pulse rounded-xl border p-4 backdrop-blur dark:border-white/10"
            >
              <div class="flex min-w-0 items-center gap-3">
                <span class="bg-wp-control-neutral-200/70 h-10 w-10 shrink-0 rounded-lg dark:bg-white/10" />
                <div class="min-w-0 flex-1 space-y-2">
                  <div class="bg-wp-control-neutral-200/70 h-4 w-2/3 rounded-full dark:bg-white/10" />
                  <div class="bg-wp-control-neutral-200/70 h-3 w-1/3 rounded-full dark:bg-white/10" />
                </div>
                <span class="bg-wp-control-neutral-200/70 h-5 w-5 shrink-0 rounded-full dark:bg-white/10" />
              </div>
              <div
                class="border-wp-background-400/60 mt-3 flex min-w-0 items-center gap-2 border-t pt-3 dark:border-white/5"
              >
                <span class="bg-wp-control-neutral-200/70 h-7 w-7 shrink-0 rounded-full dark:bg-white/10" />
                <span class="bg-wp-control-neutral-200/70 h-3 flex-1 rounded-full dark:bg-white/10" />
                <span class="bg-wp-control-neutral-200/70 h-3 w-12 shrink-0 rounded-full dark:bg-white/10" />
              </div>
            </div>
          </div>

          <div
            v-else-if="repos.length === 0 && search === ''"
            class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 relative overflow-hidden rounded-2xl border p-8 text-center backdrop-blur md:p-14 dark:border-white/10"
          >
            <div
              class="pointer-events-none absolute inset-0 bg-[radial-gradient(ellipse_at_50%_0%,rgba(246,96,8,0.16),transparent_60%)]"
            />
            <div class="relative mx-auto flex max-w-xl flex-col items-center gap-5">
              <span
                class="border-int-wp-primary-400/30 bg-int-wp-primary-400/10 text-int-wp-primary-400 flex h-16 w-16 items-center justify-center rounded-2xl border shadow-[0_0_40px_-8px_rgba(246,96,8,0.6)]"
              >
                <Icon :name="forgeIcon" class="h-8 w-8" />
              </span>
              <div class="flex flex-col gap-2">
                <h2 class="text-wp-text-100 text-2xl font-semibold tracking-tight">
                  {{ $t('repositories.empty.title') }}
                </h2>
                <p class="text-wp-text-alt-100 mx-auto max-w-md text-sm">{{ $t('repositories.empty.desc') }}</p>
              </div>
              <div class="flex flex-wrap items-center justify-center gap-2">
                <Button color="primary" :to="{ name: 'repo-add' }" start-icon="plus" :text="$t('repo.add')" />
                <Button
                  color="glass"
                  start-icon="refresh"
                  :text="$t('repositories.refresh')"
                  :is-loading="isRefreshing"
                  @click="refreshRepositories"
                />
              </div>
              <p
                v-if="forges.length > 0"
                class="border-wp-control-neutral-300/60 bg-wp-control-neutral-100/60 text-wp-text-alt-100 inline-flex items-center gap-2 rounded-full border px-3 py-1 text-[11px] dark:border-white/10 dark:bg-white/5"
              >
                <span class="bg-wp-state-ok-100 h-1.5 w-1.5 rounded-full shadow-[0_0_8px_rgba(46,160,67,0.8)]" />
                {{ $t('repositories.empty.connected', { forge: connectedForge }) }}
              </p>
              <p v-else class="text-wp-text-alt-100 text-xs">{{ $t('repositories.empty.hint') }}</p>
            </div>
          </div>

          <div
            v-else-if="reposLastActivity.length === 0"
            class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 rounded-2xl border p-10 text-center backdrop-blur dark:border-white/10"
          >
            <span
              class="border-wp-background-400/60 bg-wp-background-100 text-wp-text-alt-100 mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-2xl border dark:border-white/10 dark:bg-white/5"
            >
              <Icon name="search" class="h-7 w-7" />
            </span>
            <h2 class="text-wp-text-100 text-lg font-semibold">
              {{ $t('repositories.search.no_results', { query: search }) }}
            </h2>
            <p class="text-wp-text-alt-100 mx-auto mt-1 max-w-md text-sm">{{ $t('repositories.search.desc') }}</p>
            <div class="mt-4 flex justify-center">
              <Button color="glass" :text="$t('repositories.search.clear')" @click="search = ''" />
            </div>
          </div>

          <div v-else class="grid gap-8">
            <section v-if="search === '' && reposLastAccess.length > 0 && repos.length > 4" class="flex flex-col gap-4">
              <div class="flex flex-col gap-1">
                <div class="flex items-center gap-2">
                  <span class="bg-int-wp-primary-400 h-1 w-6 rounded-full" />
                  <h2 class="text-wp-text-100 text-lg font-semibold">{{ $t('repositories.last.title') }}</h2>
                </div>
                <span class="text-wp-text-alt-100 text-sm">{{ $t('repositories.last.desc') }}</span>
              </div>
              <div class="grid grid-cols-1 gap-4 md:grid-cols-2">
                <RepoItem v-for="repo in reposLastAccess" :key="repo.id" :repo="repo" />
              </div>
            </section>

            <section class="flex flex-col gap-4">
              <div class="flex flex-col gap-1">
                <div class="flex items-center gap-2">
                  <span class="bg-int-wp-primary-400 h-1 w-6 rounded-full" />
                  <h2 class="text-wp-text-100 text-lg font-semibold">
                    {{ search === '' ? $t('repositories.all.title') : $t('repositories.search.results') }}
                  </h2>
                </div>
                <span class="text-wp-text-alt-100 text-sm">
                  {{
                    search === ''
                      ? $t('repositories.all.desc')
                      : $t('repositories.search.results_desc', { query: search })
                  }}
                </span>
              </div>
              <div class="grid grid-cols-1 gap-4 md:grid-cols-2">
                <RepoItem v-for="repo in reposLastActivity" :key="repo.id" :repo="repo" />
              </div>
            </section>
          </div>
        </Transition>
      </div>
    </div>
  </Scaffold>
</template>

<script lang="ts" setup>
import { computed, onMounted, ref } from 'vue';
import { useI18n } from 'vue-i18n';

import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import Scaffold from '~/components/layout/scaffold/Scaffold.vue';
import RepoItem from '~/components/repo/RepoItem.vue';
import { useAsyncAction } from '~/compositions/useAsyncAction';
import useApiClient from '~/compositions/useApiClient';
import useRepos from '~/compositions/useRepos';
import { useRepoSearch } from '~/compositions/useRepoSearch';
import { useWPTitle } from '~/compositions/useWPTitle';
import type { Forge } from '~/lib/api/types';
import { useRepoStore } from '~/store/repos';

const apiClient = useApiClient();
const repoStore = useRepoStore();
const forges = ref<Forge[]>([]);

const { sortReposByLastAccess, sortReposByLastActivity, repoWithLastPipeline } = useRepos();
const repos = computed(() => Object.values(repoStore.ownedRepos).map((r) => repoWithLastPipeline(r)));

const forgeIcons: Record<string, IconNames> = {
  github: 'github',
  gitlab: 'gitlab',
  gitea: 'gitea',
  forgejo: 'forgejo',
  bitbucket: 'bitbucket',
  'bitbucket-dc': 'bitbucket-dc',
  addon: 'repo',
};
const forgeLabels: Record<string, string> = {
  github: 'GitHub',
  gitlab: 'GitLab',
  gitea: 'Gitea',
  forgejo: 'Forgejo',
  bitbucket: 'Bitbucket',
  'bitbucket-dc': 'Bitbucket DC',
  addon: 'Addon',
};
const primaryForge = computed(() => forges.value[0]);
const forgeIcon = computed<IconNames>(() => forgeIcons[primaryForge.value?.type ?? ''] ?? 'repo');
const connectedForge = computed(() => {
  const forge = primaryForge.value;
  if (!forge) return '';
  const label = forgeLabels[forge.type] ?? forge.type;
  const rawUrl = forge.url || forge.oauth_host;
  if (!rawUrl) return label;
  try {
    return `${label} · ${new URL(rawUrl).host}`;
  } catch {
    return label;
  }
});

const activeStatuses = new Set(['blocked', 'pending', 'running', 'started']);
const attentionStatuses = new Set(['declined', 'error', 'failure', 'killed']);

const activePipelines = computed(
  () => repos.value.filter((repo) => repo.last_pipeline && activeStatuses.has(repo.last_pipeline.status)).length,
);
const attentionPipelines = computed(
  () => repos.value.filter((repo) => repo.last_pipeline && attentionStatuses.has(repo.last_pipeline.status)).length,
);

const reposLastAccess = computed(() => sortReposByLastAccess(repos.value || []).slice(0, 4));

const search = ref('');
const loading = ref(repos.value.length === 0);
const { searchedRepos } = useRepoSearch(repos, search);
const reposLastActivity = computed(() => sortReposByLastActivity(searchedRepos.value || []));

const { doSubmit: refreshRepositories, isLoading: isRefreshing } = useAsyncAction(async () => {
  await repoStore.refreshRepos();
  await repoStore.loadRepos();
});

onMounted(async () => {
  loading.value = repos.value.length === 0;
  try {
    const [forgeList] = await Promise.all([apiClient.getForges(), repoStore.loadRepos()]);
    forges.value = forgeList ?? [];
  } finally {
    loading.value = false;
  }
});

const { t } = useI18n();
useWPTitle(computed(() => [t('repositories.title')]));
</script>

<style scoped>
.fade-enter-active,
.fade-leave-active {
  transition: all 0.2s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>
