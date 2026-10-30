<template>
  <div class="space-y-2">
    <ListItem
      v-for="pullRequest in pullRequests"
      :key="pullRequest.index"
      class="text-wp-text-100 gap-3"
      :to="{ name: 'repo-pull-request', params: { pullRequest: pullRequest.index } }"
    >
      <span
        class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
      >
        <Icon name="pull-request" class="h-4 w-4" />
      </span>
      <Badge :value="`#${pullRequest.index}`" />
      <span class="text-wp-text-100 min-w-0 flex-1 truncate text-sm font-medium">{{ pullRequest.title }}</span>
      <Icon name="chevron-right" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
    </ListItem>
    <div v-if="loading" class="text-wp-text-100 flex justify-center py-6">
      <Icon name="spinner" class="text-wp-text-alt-100 animate-spin" />
    </div>
    <div
      v-else-if="pullRequests.length === 0"
      class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 flex flex-col items-center gap-2 rounded-xl border p-8 text-center dark:border-white/10"
    >
      <span
        class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-10 w-10 items-center justify-center rounded-xl border dark:border-white/10 dark:bg-white/5"
      >
        <Icon name="pull-request" class="h-5 w-5" />
      </span>
      <p class="text-wp-text-alt-100 text-sm">
        {{ $t('empty_list', { entity: $t('repo.pull_requests') }) }}
      </p>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed, watch } from 'vue';
import { useI18n } from 'vue-i18n';

import Badge from '~/components/atomic/Badge.vue';
import Icon from '~/components/atomic/Icon.vue';
import ListItem from '~/components/atomic/ListItem.vue';
import useApiClient from '~/compositions/useApiClient';
import { requiredInject } from '~/compositions/useInjectProvide';
import { usePagination } from '~/compositions/usePaginate';
import { useWPTitle } from '~/compositions/useWPTitle';
import type { PullRequest } from '~/lib/api/types';

const apiClient = useApiClient();

const repo = requiredInject('repo');
if (!repo.value.pr_enabled || !repo.value.allow_pr) {
  throw new Error('Unexpected: pull requests are disabled for repo');
}

async function loadPullRequests(page: number): Promise<PullRequest[]> {
  return apiClient.getRepoPullRequests(repo.value.id, { page });
}

const { resetPage, data: pullRequests, loading } = usePagination(loadPullRequests);

watch(repo, resetPage);

const { t } = useI18n();
useWPTitle(computed(() => [t('repo.pull_requests'), repo.value.full_name]));
</script>
