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

    <div class="text-wp-text-100 space-y-3">
      <DataTable v-if="repos && repos.length > 0" :columns="columns">
        <div v-for="repo in repos" :key="repo.id" class="wp-table-row">
          <div class="flex min-w-0 items-center gap-2.5">
            <span
              class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
            >
              <Icon name="repo" class="h-4 w-4" />
            </span>
            <span class="text-wp-text-100 truncate text-sm font-medium">{{ repo.full_name }}</span>
          </div>

          <div>
            <span
              class="inline-flex items-center gap-1.5 text-xs"
              :class="repo.active ? 'text-wp-state-ok-100' : 'text-wp-text-alt-100'"
            >
              <span
                class="h-1.5 w-1.5 rounded-full"
                :class="repo.active ? 'bg-wp-state-ok-100' : 'bg-wp-state-neutral-100'"
              />
              {{ repo.active ? $t('repo.settings.actions.active') : $t('admin.settings.repos.disabled') }}
            </span>
          </div>

          <div class="flex items-center justify-end gap-1">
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
        </div>
      </DataTable>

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

import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import DataTable from '~/components/layout/DataTable.vue';
import type { TableColumn } from '~/components/layout/DataTable.vue';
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

const columns = computed<TableColumn[]>(() => [
  { key: 'repository', label: i18n.t('table.repository') },
  { key: 'status', label: i18n.t('table.status'), width: '9rem' },
  { key: 'actions', label: i18n.t('table.actions'), width: '5.5rem', align: 'right' },
]);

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
