<template>
  <div class="flex flex-col gap-4">
    <div class="flex flex-wrap items-end justify-between gap-3">
      <div>
        <div class="text-wp-text-alt-100 flex items-center gap-2 text-[10px] font-semibold tracking-wider uppercase">
          <Icon name="settings" class="text-int-wp-primary-400 h-3.5 w-3.5" />
          {{ $t('admin_dashboard.control_center') }}
        </div>
        <h1 class="text-wp-text-100 mt-1 text-2xl font-semibold tracking-tight">
          {{ $t('admin_dashboard.title') }}
        </h1>
        <p class="text-wp-text-alt-100 text-sm">{{ $t('admin_dashboard.desc') }}</p>
      </div>

      <span
        class="inline-flex items-center gap-2 rounded-full border px-3 py-1 text-xs font-medium"
        :class="
          systemHealthy
            ? 'border-wp-state-ok-100/30 bg-wp-state-ok-100/10 text-wp-state-ok-100'
            : 'border-wp-state-warn-100/30 bg-wp-state-warn-100/10 text-wp-state-warn-100'
        "
      >
        <span class="h-1.5 w-1.5 rounded-full" :class="systemHealthy ? 'bg-wp-state-ok-100' : 'bg-wp-state-warn-100'" />
        {{ systemHealthy ? $t('admin_dashboard.healthy') : $t('admin_dashboard.attention') }}
      </span>
    </div>

    <div v-if="loading" class="flex justify-center py-16">
      <Icon name="spinner" class="text-wp-text-alt-100 animate-spin" />
    </div>

    <template v-else>
      <div class="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
        <div
          v-for="stat in stats"
          :key="stat.label"
          class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 rounded-xl border p-4 backdrop-blur dark:border-white/10"
        >
          <div
            class="text-wp-text-alt-100 flex items-center gap-1.5 text-[10px] font-semibold tracking-wider uppercase"
          >
            <Icon :name="stat.icon" class="h-3.5 w-3.5" />
            {{ stat.label }}
          </div>
          <div class="text-wp-text-100 mt-2 text-2xl font-semibold tabular-nums">{{ stat.value }}</div>
          <div class="text-wp-text-alt-100 mt-0.5 text-[11px]">{{ stat.hint }}</div>
        </div>
      </div>

      <div class="grid gap-3 xl:grid-cols-[1.35fr_1fr]">
        <section class="flex min-w-0 flex-col gap-2">
          <div class="flex items-center justify-between">
            <h2 class="text-wp-text-100 text-sm font-semibold">{{ $t('admin.settings.queue.queue') }}</h2>
            <router-link
              :to="{ name: 'admin-settings-queue' }"
              class="text-wp-text-alt-100 hover:text-int-wp-primary-400 inline-flex items-center gap-1 text-[11px] transition-colors"
            >
              {{ $t('admin_dashboard.open') }}
              <Icon name="chevron-right" class="h-3.5 w-3.5" />
            </router-link>
          </div>
          <AdminQueueStats :stats="queueInfo?.stats" />
        </section>

        <section class="flex min-w-0 flex-col gap-2">
          <div class="flex items-center justify-between">
            <h2 class="text-wp-text-100 text-sm font-semibold">{{ $t('admin_dashboard.fleet') }}</h2>
            <router-link
              :to="{ name: 'admin-settings-agents' }"
              class="text-wp-text-alt-100 hover:text-int-wp-primary-400 inline-flex items-center gap-1 text-[11px] transition-colors"
            >
              {{ $t('admin_dashboard.open') }}
              <Icon name="chevron-right" class="h-3.5 w-3.5" />
            </router-link>
          </div>

          <div
            class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 flex min-h-[120px] flex-col gap-2 rounded-xl border p-3 backdrop-blur dark:border-white/10"
          >
            <div
              v-for="agent in fleet"
              :key="agent.id"
              class="border-wp-background-400/50 bg-wp-background-100/40 flex items-center gap-2.5 rounded-lg border p-2 dark:border-white/5 dark:bg-white/5"
            >
              <span
                class="bg-wp-control-neutral-200/60 text-wp-text-alt-100 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg dark:bg-white/10"
              >
                <Icon name="agent" class="h-4 w-4" />
              </span>
              <div class="min-w-0 flex-1">
                <div class="text-wp-text-100 truncate text-xs font-medium">
                  {{ agent.name || `Agent ${agent.id}` }}
                </div>
                <div class="text-wp-text-alt-100 truncate text-[10px]">
                  {{ agent.platform || $t('repo.cockpit.no_data') }} {{ separator }}
                  {{ agent.backend || $t('repo.cockpit.no_data') }}
                </div>
              </div>
              <span
                class="flex items-center gap-1.5 text-[10px]"
                :class="agentOnline(agent) ? 'text-wp-state-ok-100' : 'text-wp-text-alt-100'"
              >
                <span
                  class="h-1.5 w-1.5 rounded-full"
                  :class="agentOnline(agent) ? 'bg-wp-state-ok-100' : 'bg-wp-state-neutral-100'"
                />
                {{ agent.last_contact ? timeAgo(agent.last_contact * 1000) : $t('admin.settings.agents.never') }}
              </span>
            </div>
            <p v-if="fleet.length === 0" class="text-wp-text-alt-100 m-auto text-xs">
              {{ $t('admin_dashboard.no_agents') }}
            </p>
          </div>
        </section>
      </div>

      <section class="flex flex-col gap-2">
        <h2 class="text-wp-text-100 text-sm font-semibold">{{ $t('admin_dashboard.manage') }}</h2>
        <div class="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
          <router-link
            v-for="link in quickLinks"
            :key="link.label"
            :to="link.to"
            class="group border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 hover:border-int-wp-primary-400/40 hover:bg-wp-control-neutral-100/70 flex items-center gap-3 rounded-xl border p-4 backdrop-blur transition-colors dark:border-white/10 dark:hover:bg-white/5"
          >
            <span
              class="bg-int-wp-primary-400/10 text-int-wp-primary-400 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg"
            >
              <Icon :name="link.icon" class="h-4 w-4" />
            </span>
            <div class="min-w-0 flex-1">
              <div class="text-wp-text-100 truncate text-sm font-medium">{{ link.label }}</div>
              <div class="text-wp-text-alt-100 truncate text-[11px]">{{ link.hint }}</div>
            </div>
            <Icon
              name="chevron-right"
              class="text-wp-text-alt-100 h-4 w-4 shrink-0 transition-transform group-hover:translate-x-0.5"
            />
          </router-link>
        </div>
      </section>

      <section
        class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 flex flex-wrap items-center gap-4 rounded-xl border p-4 backdrop-blur dark:border-white/10"
      >
        <img :src="logo" class="h-12 w-12 drop-shadow-[0_8px_20px_rgba(246,96,8,0.25)]" alt="LynxCI" />
        <div class="min-w-0 flex-1">
          <i18n-t keypath="running_version" tag="p" class="text-wp-text-100 text-sm">
            <span class="font-semibold">{{ version?.current }}</span>
          </i18n-t>
        </div>
        <Error v-if="version?.needsUpdate">
          <i18n-t keypath="update_lynxci" tag="span">
            <a
              v-if="!version.usesNext"
              :href="`https://github.com/PorKeat/LynxCI/releases/tag/${version.latest}`"
              target="_blank"
              rel="noopener noreferrer"
              class="underline"
            >
              {{ version.latest }}
            </a>
            <span v-else>{{ version.latest }}</span>
          </i18n-t>
        </Error>
      </section>
    </template>
  </div>
</template>

<script lang="ts" setup>
import { computed, onMounted, ref } from 'vue';
import { useI18n } from 'vue-i18n';

import logo from '~/assets/logo.png';
import Error from '~/components/atomic/Error.vue';
import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import AdminQueueStats from '~/components/admin/settings/queue/AdminQueueStats.vue';
import { useDate } from '~/compositions/useDate';
import useApiClient from '~/compositions/useApiClient';
import { useVersion } from '~/compositions/useVersion';
import { useWPTitle } from '~/compositions/useWPTitle';
import type { Agent, Forge, QueueInfo, Repo, User } from '~/lib/api/types';

const apiClient = useApiClient();
const { t } = useI18n();
const { timeAgo } = useDate();
const version = useVersion();
const separator = '·';

const loading = ref(true);
const queueInfo = ref<QueueInfo>();
const agents = ref<Agent[]>([]);
const repos = ref<Repo[]>([]);
const users = ref<User[]>([]);
const forges = ref<Forge[]>([]);

const queueTasks = computed(
  () =>
    (queueInfo.value?.stats.running_count ?? 0) +
    (queueInfo.value?.stats.pending_count ?? 0) +
    (queueInfo.value?.stats.waiting_on_deps_count ?? 0),
);
const onlineAgents = computed(
  () => agents.value.filter((agent) => agent.last_contact && Date.now() / 1000 - agent.last_contact < 120).length,
);
const systemHealthy = computed(() => !queueInfo.value?.paused && forges.value.length > 0 && agents.value.length > 0);
const fleet = computed(() => agents.value.slice(0, 4));

const stats = computed<{ label: string; value: number; hint: string; icon: IconNames }[]>(() => [
  {
    label: t('admin.settings.queue.queue'),
    value: queueTasks.value,
    hint: t('admin.settings.queue.tasks'),
    icon: 'pulse',
  },
  {
    label: t('admin.settings.agents.agents'),
    value: agents.value.length,
    hint: t('admin_dashboard.online_agents', { online: onlineAgents.value, total: agents.value.length }),
    icon: 'agent',
  },
  {
    label: t('admin.settings.repos.repos'),
    value: repos.value.length,
    hint: t('admin_dashboard.active_repos', { active: repos.value.filter((repo) => repo.active).length }),
    icon: 'repo',
  },
  {
    label: t('forges'),
    value: forges.value.length,
    hint: t('admin_dashboard.connected_forges', { count: forges.value.length }),
    icon: 'forge',
  },
]);

const quickLinks = computed(() => [
  {
    label: t('admin.settings.repos.repos'),
    hint: t('admin_dashboard.active_repos', { active: repos.value.filter((repo) => repo.active).length }),
    icon: 'repo' as IconNames,
    to: { name: 'admin-settings-repos' },
  },
  {
    label: t('admin.settings.users.users'),
    hint: String(users.value.length),
    icon: 'user' as IconNames,
    to: { name: 'admin-settings-users' },
  },
  {
    label: t('forges'),
    hint: t('admin_dashboard.connected_forges', { count: forges.value.length }),
    icon: 'forge' as IconNames,
    to: { name: 'admin-settings-forges' },
  },
]);

function agentOnline(agent: Agent) {
  return !!agent.last_contact && Date.now() / 1000 - agent.last_contact < 120;
}

async function load() {
  loading.value = true;
  try {
    const [queue, agentList, repoList, userList, forgeList] = await Promise.all([
      apiClient.getQueueInfo(),
      apiClient.getAgents({ page: 1 }),
      apiClient.getAllRepos({ page: 1 }),
      apiClient.getUsers({ page: 1 }),
      apiClient.getForges({ page: 1 }),
    ]);
    queueInfo.value = queue;
    agents.value = agentList ?? [];
    repos.value = repoList ?? [];
    users.value = userList ?? [];
    forges.value = forgeList ?? [];
  } finally {
    loading.value = false;
  }
}

onMounted(load);

useWPTitle(computed(() => [t('admin_dashboard.title'), t('admin.settings.settings')]));
</script>
