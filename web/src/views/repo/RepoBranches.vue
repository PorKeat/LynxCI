<template>
  <div class="space-y-2">
    <ListItem
      v-for="branch in branchesWithDefaultBranchFirst"
      :key="branch"
      class="text-wp-text-100 gap-3"
      :to="{ name: 'repo-branch', params: { branch } }"
    >
      <span
        class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
      >
        <Icon name="branch" class="h-4 w-4" />
      </span>
      <span class="min-w-0 flex-1 truncate text-sm font-medium">{{ branch }}</span>
      <Badge v-if="branch === repo?.default_branch" :value="$t('default')" />
      <Icon name="chevron-right" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
    </ListItem>
    <div v-if="loading" class="text-wp-text-100 flex justify-center py-6">
      <Icon name="spinner" class="text-wp-text-alt-100 animate-spin" />
    </div>
    <div
      v-else-if="branches.length === 0"
      class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 flex flex-col items-center gap-2 rounded-xl border p-8 text-center dark:border-white/10"
    >
      <span
        class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-10 w-10 items-center justify-center rounded-xl border dark:border-white/10 dark:bg-white/5"
      >
        <Icon name="branch" class="h-5 w-5" />
      </span>
      <p class="text-wp-text-alt-100 text-sm">
        {{ $t('empty_list', { entity: $t('repo.branches') }) }}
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

const apiClient = useApiClient();

const repo = requiredInject('repo');

async function loadBranches(page: number): Promise<string[]> {
  return apiClient.getRepoBranches(repo.value.id, { page });
}

const { resetPage, data: branches, loading } = usePagination(loadBranches);

const branchesWithDefaultBranchFirst = computed(() =>
  branches.value.toSorted((a, b) => {
    if (a === repo.value.default_branch) {
      return -1;
    }

    if (b === repo.value.default_branch) {
      return 1;
    }

    return 0;
  }),
);

watch(repo, resetPage);

const { t } = useI18n();
useWPTitle(computed(() => [t('repo.branches'), repo.value.full_name]));
</script>
