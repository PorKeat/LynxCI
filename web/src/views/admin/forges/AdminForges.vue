<template>
  <Settings :title="$t('forges')" :description="$t('forges_desc')">
    <template #headerActions>
      <Button :text="$t('add_forge')" start-icon="plus" :to="{ name: 'admin-settings-forge-create' }" />
    </template>

    <div class="text-wp-text-100 space-y-2">
      <ListItem v-for="forge in forges" :key="forge.id" class="gap-3">
        <span
          class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
        >
          <Icon name="forge" class="h-4 w-4" />
        </span>
        <span class="min-w-0 flex-1 truncate text-sm font-medium">
          {{ forge.url.replace(/http(s):\/\//, '') }}
        </span>
        <Badge :value="forge.type" />
        <div class="ml-auto flex shrink-0 items-center gap-1">
          <IconButton
            icon="edit"
            :title="$t('edit_forge')"
            :to="{ name: 'admin-settings-forge', params: { forgeId: forge.id } }"
          />
          <IconButton
            icon="trash"
            :title="$t('delete_forge')"
            class="hover:text-wp-error-100"
            :is-loading="isDeleting"
            @click="deleteForge(forge)"
          />
        </div>
      </ListItem>

      <div v-if="loading" class="flex justify-center py-6">
        <Icon name="spinner" class="text-wp-text-alt-100 animate-spin" />
      </div>
      <div
        v-else-if="forges?.length === 0"
        class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 flex flex-col items-center gap-2 rounded-xl border p-8 text-center dark:border-white/10"
      >
        <span
          class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-10 w-10 items-center justify-center rounded-xl border dark:border-white/10 dark:bg-white/5"
        >
          <Icon name="forge" class="h-5 w-5" />
        </span>
        <p class="text-wp-text-alt-100 text-sm">{{ $t('no_forges') }}</p>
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
import type { Forge } from '~/lib/api/types';

const apiClient = useApiClient();
const notifications = useNotifications();
const { t } = useI18n();

useWPTitle(computed(() => [t('forges'), t('admin.settings.settings')]));

async function loadForges(page: number): Promise<Forge[] | null> {
  return apiClient.getForges({ page });
}

const { resetPage, data: forges, loading } = usePagination(loadForges);

const { doSubmit: deleteForge, isLoading: isDeleting } = useAsyncAction(async (_forge: Forge) => {
  // eslint-disable-next-line no-alert
  if (!confirm(t('forge_delete_confirm'))) {
    return;
  }

  await apiClient.deleteForge(_forge);
  notifications.notify({ title: t('forge_deleted'), type: 'success' });
  await resetPage();
});
</script>
