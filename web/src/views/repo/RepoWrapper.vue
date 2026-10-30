<template>
  <Scaffold v-if="repo && repoPermissions && route.meta.repoHeader" enable-tabs>
    <template #title>
      <span class="flex min-w-0 items-center gap-1.5">
        <router-link
          :to="{ name: 'org', params: { orgId: repo.org_id } }"
          class="text-wp-text-alt-100 hover:text-wp-text-100 truncate text-base font-normal transition-colors"
          >{{ repo.owner }}</router-link>
        <span class="text-wp-text-alt-100/60">{{ ownerSeparator }}</span>
        <span class="text-wp-text-100 truncate text-base font-semibold">{{ repo.name }}</span>
      </span>
    </template>
    <template #headerActions>
      <span
        v-if="lastPipeline"
        class="border-wp-background-400/70 bg-wp-background-200/60 text-wp-text-100 inline-flex items-center gap-1.5 rounded-full border px-2.5 py-1 text-[11px] font-medium dark:border-white/10 dark:bg-white/5"
      >
        <span class="h-1.5 w-1.5 rounded-full" :class="statusDotClass" />
        {{ lastPipelineStatusLabel }}
      </span>
      <IconButton :href="repo.forge_url" :title="$t('repo.open_in_forge')" :icon="forgeIcon" class="forge h-8 w-8" />
      <IconButton
        v-if="repoPermissions.admin"
        :to="{ name: 'repo-settings' }"
        :title="$t('settings')"
        icon="settings"
      />
    </template>

    <template #tabActions>
      <Button
        v-if="repoPermissions.push && route.name !== 'repo-manual'"
        color="primary"
        :text="$t('repo.manual_pipeline.trigger')"
        start-icon="manual-pipeline"
        :to="{ name: 'repo-manual' }"
      />
      <Button
        v-else-if="repoPermissions.push"
        color="glass"
        :text="$t('repo.manual_pipeline.show_pipelines')"
        start-icon="back"
        :to="{ name: 'repo' }"
      />
    </template>

    <Tab icon="list-group" :to="{ name: 'repo' }" :title="$t('repo.activity')" />
    <Tab icon="branch" :to="{ name: 'repo-branches' }" match-children :title="$t('repo.branches')" />
    <Tab
      v-if="repo.pr_enabled && repo.allow_pr"
      icon="pull-request"
      :to="{ name: 'repo-pull-requests' }"
      match-children
      :title="$t('repo.pull_requests')"
    />

    <Warning v-if="permSyncFailed" class="mb-4 text-sm" :text="$t('repo.perm_sync_failed')" />
    <router-view />
  </Scaffold>
  <router-view v-else-if="repo && repoPermissions" />
</template>

<script lang="ts" setup>
import type { Ref } from 'vue';
import { computed, onMounted, ref, toRef, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import Button from '~/components/atomic/Button.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import Warning from '~/components/atomic/Warning.vue';
import Scaffold from '~/components/layout/scaffold/Scaffold.vue';
import { pipelineStatusColors } from '~/components/repo/pipeline/pipeline-status';
import Tab from '~/components/layout/scaffold/Tab.vue';
import useApiClient from '~/compositions/useApiClient';
import useAuthentication from '~/compositions/useAuthentication';
import useConfig from '~/compositions/useConfig';
import { useForgeStore } from '~/compositions/useForgeStore';
import { provide } from '~/compositions/useInjectProvide';
import useNotifications from '~/compositions/useNotifications';
import useRepos from '~/compositions/useRepos';
import type { Forge, PipelineStatus, Repo, RepoPermissions } from '~/lib/api/types';
import { usePipelineStore } from '~/store/pipelines';
import { useRepoStore } from '~/store/repos';

const props = defineProps<{
  repoId: string;
}>();

const _repoId = toRef(props, 'repoId');
const repositoryId = computed(() => Number.parseInt(_repoId.value, 10));
const repoStore = useRepoStore();
const pipelineStore = usePipelineStore();
const apiClient = useApiClient();
const notifications = useNotifications();
const { isAuthenticated, user } = useAuthentication();
const route = useRoute();
const router = useRouter();
const i18n = useI18n();
const config = useConfig();
const forgeStore = useForgeStore();
const { updateLastAccess } = useRepos();

const repo = repoStore.getRepo(repositoryId);
const repoPermissions = ref<RepoPermissions>();
const pipelines = pipelineStore.getRepoPipelines(repositoryId);
const lastPipeline = computed(() => pipelines.value?.[0]);
const ownerSeparator = '/';
const statusLabels: Record<PipelineStatus, string> = {
  blocked: i18n.t('repo.pipeline.status.blocked'),
  declined: i18n.t('repo.pipeline.status.declined'),
  error: i18n.t('repo.pipeline.status.error'),
  failure: i18n.t('repo.pipeline.status.failure'),
  killed: i18n.t('repo.pipeline.status.killed'),
  pending: i18n.t('repo.pipeline.status.pending'),
  running: i18n.t('repo.pipeline.status.running'),
  skipped: i18n.t('repo.pipeline.status.skipped'),
  canceled: i18n.t('repo.pipeline.status.canceled'),
  started: i18n.t('repo.pipeline.status.started'),
  success: i18n.t('repo.pipeline.status.success'),
};
const lastPipelineStatusLabel = computed(() => (lastPipeline.value ? statusLabels[lastPipeline.value.status] : ''));
const statusDotClass = computed(() => {
  switch (pipelineStatusColors[lastPipeline.value?.status ?? 'skipped']) {
    case 'red':
      return 'bg-wp-error-100';
    case 'green':
      return 'bg-wp-state-ok-100';
    case 'blue':
      return 'bg-wp-state-info-100';
    case 'orange':
      return 'bg-wp-state-warn-100';
    default:
      return 'bg-wp-state-neutral-100';
  }
});
provide('repo', repo as Ref<Repo>); // can't be undefined because of v-if in template
provide('repo-permissions', repoPermissions as Ref<RepoPermissions>); // can't be undefined because of v-if in template
provide('pipelines', pipelines);
const forge = ref<Forge>();
const forgeIcon = computed<IconNames>(() => {
  if (forge.value && forge.value.type !== 'addon') {
    return forge.value.type;
  }
  return 'repo';
});

async function loadRepo() {
  repoPermissions.value = await apiClient.getRepoPermissions(repositoryId.value);
  if (!repoPermissions.value.pull) {
    notifications.notify({ type: 'error', title: i18n.t('repo.not_allowed') });
    // no access and not authenticated, redirect to login
    if (!isAuthenticated) {
      await router.replace({ name: 'login', query: { url: route.fullPath } });
      return;
    }
    await router.replace({ name: 'home' });
    return;
  }

  await repoStore.loadRepo(repositoryId.value);
  await pipelineStore.loadRepoPipelines(repositoryId.value);

  if (repo.value) {
    forge.value = (await forgeStore.getForge(repo.value?.forge_id)).value;
  }
  updateLastAccess(repositoryId.value);
}

onMounted(() => {
  loadRepo();
});

watch([repositoryId], () => {
  loadRepo();
});

// the server re-syncs permissions older than the interval with the forge on every request,
// so a still-outdated timestamp means the sync failed
const permSyncFailed = computed(() => {
  if (!user || user.admin || !repo.value || !repoPermissions.value || user.forge_id !== repo.value.forge_id) {
    return false;
  }
  return repoPermissions.value.synced + config.permSyncInterval < Date.now() / 1000;
});
</script>
