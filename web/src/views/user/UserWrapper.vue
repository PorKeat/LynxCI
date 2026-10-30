<template>
  <SettingsLayout :title="$t('user.settings.settings')" :sections="sections">
    <template #headerActions>
      <Button :text="$t('logout')" :to="`${address}/logout`" />
    </template>

    <router-view />
  </SettingsLayout>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import Button from '~/components/atomic/Button.vue';
import SettingsLayout from '~/components/layout/SettingsLayout.vue';
import type { SettingsSection } from '~/components/layout/SettingsLayout.vue';
import useConfig from '~/compositions/useConfig';

const { t } = useI18n();
const { userRegisteredAgents } = useConfig();

const address = `${window.location.protocol}//${window.location.host}${useConfig().rootPath}`;

const sections = computed<SettingsSection[]>(() => [
  { name: 'user', title: t('user.settings.general.general'), icon: 'settings-outline', to: { name: 'user' } },
  { name: 'user-secrets', title: t('secrets.secrets'), icon: 'secret', to: { name: 'user-secrets' } },
  { name: 'user-registries', title: t('registries.registries'), icon: 'docker', to: { name: 'user-registries' } },
  {
    name: 'user-cli-and-api',
    title: t('user.settings.cli_and_api.cli_and_api'),
    icon: 'console',
    to: { name: 'user-cli-and-api' },
  },
  ...(userRegisteredAgents
    ? [
        {
          name: 'user-agents',
          title: t('admin.settings.agents.agents'),
          icon: 'agent' as const,
          to: { name: 'user-agents' },
        },
      ]
    : []),
]);
</script>
