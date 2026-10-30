<template>
  <Settings :title="$t('admin.settings.repos.repos')" :description="$t('admin.settings.repos.desc')">
    <template #headerActions>
      <Button
        start-icon="heal"
        :is-loading="isRepairingRepos"
        :text="$t('admin.settings.repos.repair.repair')"
        @click="repairRepos"
      />
    </template>

    <div class="text-wp-text-100 space-y-2">
      <ListItem v-for="repo in repos" :key="repo.id" class="gap-3">
        <span
          class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
        >
          <Icon name="repo" class="h-4 w-4" />
        </span>
        <div class="min-w-0 flex-1">
          <div class="text-wp-text-100 truncate text-sm font-medium">{{ repo.full_name }}</div>
          <div v-if="!repo.active" class="mt-1.5 flex flex-wrap gap-1">
            <Badge :value="$t('admin.settings.repos.disabled')" />
          </div>
        </div>
        <div class="ml-auto flex shrink-0 items-center gap-1">
          <IconButton
            icon="chevron-right"
            :title="$t('admin.settings.repos.view')"
            :to="{ name: 'repo', params: { repoId: repo.id } }"
          />
          <IconButton
            icon="settings-outline"
            :title="$t('admin.settings.repos.settings')"
            :to="{ name: 'repo-settings', params: { repoId: repo.id } }"
          />
        </div>
      </ListItem>

      <div v-if="loading" class="flex justify-center py-6">
        <Icon name="spinner" class="text-wp-text-alt-100 animate-spin" />
      </div>
      <div
        v-else-if="repos?.length === 0"
        class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 flex flex-col items-center gap-2 rounded-xl border p-8 text-center dark:border-white/10"
      >
        <span
          class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-10 w-10 items-center justify-center rounded-xl border dark:border-white/10 dark:bg-white/5"
        >
          <Icon name="repo" class="h-5 w-5" />
        </span>
        <p class="text-wp-text-alt-100 text-sm">{{ $t('admin.settings.repos.none') }}</p>
      </div>
    </div>
  </Settings>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import Badge from '~/components/atomic/Badge.vue';
import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import ListItem from '~/components/atomic/ListItem.vue';
import Settings from '~/components/layout/Settings.vue';
import useApiClient from '~/compositions/useApiClient';
import { useAsyncAction } from '~/compositions/useAsyncAction';
import useNotifications from '~/compositions/useNotifications';
import { usePagination } from '~/compositions/usePaginate';
import { useWPTitle } from '~/compositions/useWPTitle';
import type { Repo } from '~/lib/api/types';

const apiClient = useApiClient();
const notifications = useNotifications();
const i18n = useI18n();

async function loadRepos(page: number): Promise<Repo[] | null> {
  return apiClient.getAllRepos({ page });
}

const { data: repos, loading } = usePagination(loadRepos);

const { doSubmit: repairRepos, isLoading: isRepairingRepos } = useAsyncAction(async () => {
  await apiClient.repairAllRepos();
  notifications.notify({ title: i18n.t('admin.settings.repos.repair.success'), type: 'success' });
});

useWPTitle(computed(() => [i18n.t('admin.settings.repos.repos'), i18n.t('admin.settings.settings')]));
</script>
