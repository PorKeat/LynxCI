<template>
  <Settings :title="$t('admin.settings.orgs.orgs')" :description="$t('admin.settings.orgs.desc')">
    <div class="text-wp-text-100 space-y-2">
      <ListItem v-for="org in orgs" :key="org.id" class="gap-3">
        <span
          class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
        >
          <Icon name="org" class="h-4 w-4" />
        </span>
        <span class="min-w-0 flex-1 truncate text-sm font-medium">{{ org.name }}</span>
        <div class="ml-auto flex shrink-0 items-center gap-1">
          <IconButton
            icon="chevron-right"
            :title="$t('admin.settings.orgs.view')"
            :to="{ name: 'org', params: { orgId: org.id } }"
          />
          <IconButton
            icon="settings-outline"
            :title="$t('admin.settings.orgs.org_settings')"
            :to="{ name: 'org-settings', params: { orgId: org.id } }"
          />
          <IconButton
            icon="trash"
            :title="$t('admin.settings.orgs.delete_org')"
            class="hover:text-wp-error-100"
            :is-loading="isDeleting"
            @click="deleteOrg(org)"
          />
        </div>
      </ListItem>

      <div v-if="loading" class="flex justify-center py-6">
        <Icon name="spinner" class="text-wp-text-alt-100 animate-spin" />
      </div>
      <div
        v-else-if="orgs?.length === 0"
        class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 flex flex-col items-center gap-2 rounded-xl border p-8 text-center dark:border-white/10"
      >
        <span
          class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-10 w-10 items-center justify-center rounded-xl border dark:border-white/10 dark:bg-white/5"
        >
          <Icon name="org" class="h-5 w-5" />
        </span>
        <p class="text-wp-text-alt-100 text-sm">{{ $t('admin.settings.orgs.none') }}</p>
      </div>
    </div>
  </Settings>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import ListItem from '~/components/atomic/ListItem.vue';
import Settings from '~/components/layout/Settings.vue';
import useApiClient from '~/compositions/useApiClient';
import { useAsyncAction } from '~/compositions/useAsyncAction';
import useNotifications from '~/compositions/useNotifications';
import { usePagination } from '~/compositions/usePaginate';
import { useWPTitle } from '~/compositions/useWPTitle';
import type { Org } from '~/lib/api/types';

const apiClient = useApiClient();
const notifications = useNotifications();
const { t } = useI18n();

async function loadOrgs(page: number): Promise<Org[] | null> {
  return apiClient.getOrgs({ page });
}

const { resetPage, data: orgs, loading } = usePagination(loadOrgs);

const { doSubmit: deleteOrg, isLoading: isDeleting } = useAsyncAction(async (_org: Org) => {
  // eslint-disable-next-line no-alert
  if (!confirm(t('admin.settings.orgs.delete_confirm'))) {
    return;
  }

  await apiClient.deleteOrg(_org);
  notifications.notify({ title: t('admin.settings.orgs.deleted'), type: 'success' });
  await resetPage();
});

useWPTitle(computed(() => [t('admin.settings.orgs.orgs'), t('admin.settings.settings')]));
</script>
