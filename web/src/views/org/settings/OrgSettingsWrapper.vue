<template>
  <SettingsLayout v-if="org" :title="org.name" :sections="sections" :go-back="goBack">
    <template #title>
      <span class="flex min-w-0 items-center gap-1.5">
        <router-link
          :to="{ name: 'org' }"
          class="text-wp-text-alt-100 hover:text-wp-text-100 truncate text-base font-normal transition-colors"
        >
          {{ org.name }}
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
import useConfig from '~/compositions/useConfig';
import { requiredInject } from '~/compositions/useInjectProvide';
import useNotifications from '~/compositions/useNotifications';
import { useRouteBack } from '~/compositions/useRouteBack';

const notifications = useNotifications();
const router = useRouter();
const { t } = useI18n();
const { userRegisteredAgents } = useConfig();

const org = requiredInject('org');
const orgPermissions = requiredInject('org-permissions');
const ownerSeparator = '/';

const sections = computed<SettingsSection[]>(() => [
  { name: 'org-settings-secrets', title: t('secrets.secrets'), icon: 'secret', to: { name: 'org-settings-secrets' } },
  {
    name: 'org-settings-registries',
    title: t('registries.registries'),
    icon: 'docker',
    to: { name: 'org-settings-registries' },
  },
  ...(userRegisteredAgents
    ? [
        {
          name: 'org-settings-agents',
          title: t('admin.settings.agents.agents'),
          icon: 'agent' as const,
          to: { name: 'org-settings-agents' },
        },
      ]
    : []),
]);

onMounted(async () => {
  if (!orgPermissions.value?.admin) {
    notifications.notify({ type: 'error', title: t('org.settings.not_allowed') });
    await router.replace({ name: 'home' });
  }
});

const goBack = useRouteBack({ name: 'org' });
</script>
