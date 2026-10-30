<template>
  <SettingsLayout :title="$t('admin.settings.settings')" :sections="sections">
    <router-view />
  </SettingsLayout>
</template>

<script lang="ts" setup>
import { computed, onMounted } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import SettingsLayout from '~/components/layout/SettingsLayout.vue';
import type { SettingsSection } from '~/components/layout/SettingsLayout.vue';
import useAuthentication from '~/compositions/useAuthentication';
import useNotifications from '~/compositions/useNotifications';

const notifications = useNotifications();
const router = useRouter();
const { t } = useI18n();
const { user } = useAuthentication();

const sections = computed<SettingsSection[]>(() => [
  { name: 'admin-settings', title: t('info'), icon: 'info', to: { name: 'admin-settings' } },
  {
    name: 'admin-settings-secrets',
    title: t('secrets.secrets'),
    icon: 'secret',
    to: { name: 'admin-settings-secrets' },
  },
  {
    name: 'admin-settings-registries',
    title: t('registries.registries'),
    icon: 'docker',
    to: { name: 'admin-settings-registries' },
  },
  {
    name: 'admin-settings-repos',
    title: t('admin.settings.repos.repos'),
    icon: 'repo',
    to: { name: 'admin-settings-repos' },
  },
  {
    name: 'admin-settings-users',
    title: t('admin.settings.users.users'),
    icon: 'user',
    to: { name: 'admin-settings-users' },
  },
  {
    name: 'admin-settings-orgs',
    title: t('admin.settings.orgs.orgs'),
    icon: 'org',
    to: { name: 'admin-settings-orgs' },
  },
  {
    name: 'admin-settings-agents',
    title: t('admin.settings.agents.agents'),
    icon: 'agent',
    to: { name: 'admin-settings-agents' },
  },
  {
    name: 'admin-settings-queue',
    title: t('admin.settings.queue.queue'),
    icon: 'tray-full',
    to: { name: 'admin-settings-queue' },
  },
  {
    name: 'admin-settings-forges',
    title: t('forges'),
    icon: 'forge',
    to: { name: 'admin-settings-forges' },
    match: ['admin-settings-forges', 'admin-settings-forge', 'admin-settings-forge-create'],
  },
]);

onMounted(async () => {
  if (!user?.admin) {
    notifications.notify({ type: 'error', title: t('admin.settings.not_allowed') });
    await router.replace({ name: 'home' });
  }
});
</script>
