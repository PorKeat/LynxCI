<template>
  <SettingsLayout :title="$t('settings')" :sections="sections" :go-back="goBack">
    <template #title>
      <span class="flex min-w-0 items-center gap-1.5">
        <router-link
          :to="{ name: 'org', params: { orgId: repo.org_id } }"
          class="text-wp-text-alt-100 hover:text-wp-text-100 truncate text-base font-normal transition-colors"
        >
          {{ repo.owner }}
        </router-link>
        <span class="text-wp-text-alt-100/60">{{ ownerSeparator }}</span>
        <router-link :to="{ name: 'repo' }" class="text-wp-text-100 truncate text-base font-medium">
          {{ repo.name }}
        </router-link>
        <span class="text-wp-text-alt-100/60">{{ ownerSeparator }}</span>
        <span class="text-wp-text-100 text-base font-semibold">{{ $t('settings') }}</span>
      </span>
    </template>

    <router-view />
  </SettingsLayout>
</template>

<script lang="ts" setup>
import { computed, onMounted } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import SettingsLayout from '~/components/layout/SettingsLayout.vue';
import type { SettingsSection } from '~/components/layout/SettingsLayout.vue';
import { requiredInject } from '~/compositions/useInjectProvide';
import useNotifications from '~/compositions/useNotifications';
import { useRouteBack } from '~/compositions/useRouteBack';

const router = useRouter();
const { t } = useI18n();
const notifications = useNotifications();

const repoPermissions = requiredInject('repo-permissions');
const repo = requiredInject('repo');
const ownerSeparator = '/';

const sections = computed<SettingsSection[]>(() => [
  {
    name: 'repo-settings',
    title: t('repo.settings.general.general'),
    icon: 'settings-outline',
    to: { name: 'repo-settings' },
  },
  {
    name: 'repo-settings-secrets',
    title: t('secrets.secrets'),
    icon: 'secret',
    to: { name: 'repo-settings-secrets' },
  },
  {
    name: 'repo-settings-registries',
    title: t('registries.registries'),
    icon: 'docker',
    to: { name: 'repo-settings-registries' },
  },
  {
    name: 'repo-settings-crons',
    title: t('repo.settings.crons.crons'),
    icon: 'cron',
    to: { name: 'repo-settings-crons' },
  },
  {
    name: 'repo-settings-badge',
    title: t('repo.settings.badge.badge'),
    icon: 'tag',
    to: { name: 'repo-settings-badge' },
  },
  {
    name: 'repo-settings-extensions',
    title: t('extensions'),
    icon: 'puzzle',
    to: { name: 'repo-settings-extensions' },
  },
  {
    name: 'repo-settings-actions',
    title: t('repo.settings.actions.actions'),
    icon: 'toolbox',
    to: { name: 'repo-settings-actions' },
  },
]);

onMounted(async () => {
  if (!repoPermissions.value.admin) {
    notifications.notify({ type: 'error', title: t('repo.settings.not_allowed') });
    await router.replace({ name: 'home' });
  }
});

const goBack = useRouteBack({ name: 'repo' });
</script>
