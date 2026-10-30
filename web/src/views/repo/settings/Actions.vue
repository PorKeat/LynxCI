<template>
  <Settings :title="$t('repo.settings.actions.actions')">
    <div class="grid gap-3 md:grid-cols-3">
      <div
        class="border-wp-background-400/70 bg-wp-background-100/50 flex flex-col gap-4 rounded-xl border p-4 dark:border-white/10 dark:bg-white/5"
      >
        <span
          class="bg-wp-state-info-100/10 text-wp-state-info-100 flex h-10 w-10 items-center justify-center rounded-xl"
        >
          <Icon name="heal" class="h-5 w-5" />
        </span>
        <h2 class="text-wp-text-100 text-sm font-semibold">{{ $t('repo.settings.actions.repair.repair') }}</h2>
        <Button
          class="mt-auto w-full"
          color="glass"
          start-icon="heal"
          :is-loading="isRepairingRepo"
          :text="$t('repo.settings.actions.repair.repair')"
          @click="repairRepo"
        />
      </div>

      <div
        class="border-wp-background-400/70 bg-wp-background-100/50 flex flex-col gap-4 rounded-xl border p-4 dark:border-white/10 dark:bg-white/5"
      >
        <span
          class="bg-wp-state-warn-100/10 text-wp-state-warn-100 flex h-10 w-10 items-center justify-center rounded-xl"
        >
          <Icon name="turn-off" class="h-5 w-5" />
        </span>
        <h2 class="text-wp-text-100 text-sm font-semibold">
          {{ isActive ? $t('repo.settings.actions.disable.disable') : $t('repo.settings.actions.enable.enable') }}
        </h2>
        <Button
          v-if="isActive"
          class="mt-auto w-full"
          color="glass"
          start-icon="turn-off"
          :is-loading="isDeactivatingRepo"
          :text="$t('repo.settings.actions.disable.disable')"
          @click="deactivateRepo"
        />
        <Button
          v-else
          class="mt-auto w-full"
          color="glass"
          start-icon="turn-off"
          :is-loading="isActivatingRepo"
          :text="$t('repo.settings.actions.enable.enable')"
          @click="activateRepo"
        />
      </div>

      <div
        class="border-wp-error-100/20 bg-wp-error-100/5 dark:bg-wp-error-100/5 flex flex-col gap-4 rounded-xl border p-4"
      >
        <span class="bg-wp-error-100/10 text-wp-error-100 flex h-10 w-10 items-center justify-center rounded-xl">
          <Icon name="trash" class="h-5 w-5" />
        </span>
        <h2 class="text-wp-text-100 text-sm font-semibold">{{ $t('repo.settings.actions.delete.delete') }}</h2>
        <Button
          class="mt-auto w-full"
          color="red"
          start-icon="trash"
          :is-loading="isDeletingRepo"
          :text="$t('repo.settings.actions.delete.delete')"
          @click="deleteRepo"
        />
      </div>
    </div>
  </Settings>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import Settings from '~/components/layout/Settings.vue';
import useApiClient from '~/compositions/useApiClient';
import { useAsyncAction } from '~/compositions/useAsyncAction';
import { requiredInject } from '~/compositions/useInjectProvide';
import useNotifications from '~/compositions/useNotifications';
import { useWPTitle } from '~/compositions/useWPTitle';

const apiClient = useApiClient();
const router = useRouter();
const notifications = useNotifications();
const i18n = useI18n();

const repo = requiredInject('repo');

const { doSubmit: repairRepo, isLoading: isRepairingRepo } = useAsyncAction(async () => {
  await apiClient.repairRepo(repo.value.id);
  notifications.notify({ title: i18n.t('repo.settings.actions.repair.success'), type: 'success' });
});

const { doSubmit: deleteRepo, isLoading: isDeletingRepo } = useAsyncAction(async () => {
  // TODO: use proper dialog
  // eslint-disable-next-line no-alert
  if (!confirm(i18n.t('repo.settings.actions.delete.confirm'))) {
    return;
  }

  await apiClient.deleteRepo(repo.value.id);
  notifications.notify({ title: i18n.t('repo.settings.actions.delete.success'), type: 'success' });
  await router.replace({ name: 'repos' });
});

const { doSubmit: activateRepo, isLoading: isActivatingRepo } = useAsyncAction(async () => {
  await apiClient.activateRepo(repo.value.forge_remote_id);
  notifications.notify({ title: i18n.t('repo.settings.actions.enable.success'), type: 'success' });
});

const { doSubmit: deactivateRepo, isLoading: isDeactivatingRepo } = useAsyncAction(async () => {
  await apiClient.deleteRepo(repo.value.id, false);
  notifications.notify({ title: i18n.t('repo.settings.actions.disable.success'), type: 'success' });
  await router.replace({ name: 'repos' });
});

const isActive = computed(() => repo?.value.active);

useWPTitle(computed(() => [i18n.t('repo.settings.actions.actions'), repo.value.full_name]));
</script>
