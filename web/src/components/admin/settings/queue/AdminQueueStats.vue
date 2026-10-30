<template>
  <div
    v-if="stats"
    class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 rounded-xl border p-5 backdrop-blur dark:border-white/10"
  >
    <div class="flex items-center justify-between gap-2">
      <h3 class="text-wp-text-alt-100 text-[11px] font-semibold tracking-wider uppercase">
        {{ $t('admin.settings.queue.stats.tasks_in_queue') }}
      </h3>
      <span class="bg-wp-state-ok-100 h-2 w-2 rounded-full shadow-[0_0_10px_rgba(46,160,67,0.7)]" />
    </div>

    <div class="text-wp-text-100 mt-2 text-3xl font-semibold tabular-nums">{{ taskCount }}</div>

    <div v-if="total > 0" class="mt-4">
      <div class="bg-wp-control-neutral-200/60 flex h-2.5 overflow-hidden rounded-full dark:bg-white/10">
        <div
          v-for="item in data"
          :key="item.key"
          class="h-full transition-all duration-500"
          :class="item.color"
          :style="{ width: `${item.percentage}%` }"
        />
      </div>
    </div>

    <div class="mt-4 grid grid-cols-2 gap-2.5 sm:grid-cols-4">
      <div
        v-for="item in data"
        :key="item.key"
        class="border-wp-background-400/50 bg-wp-background-100/40 rounded-lg border p-2.5 dark:border-white/5 dark:bg-white/5"
      >
        <div class="text-wp-text-alt-100 flex items-center gap-1.5 text-[11px]">
          <span class="h-1.5 w-1.5 rounded-full" :class="item.color" />
          <span class="truncate">{{ item.label }}</span>
        </div>
        <div class="text-wp-text-100 mt-1 text-lg font-semibold tabular-nums">{{ item.value }}</div>
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import type { QueueStats } from '~/lib/api/types/queue';

const props = defineProps<{
  stats?: QueueStats;
}>();

const { t } = useI18n();

const total = computed(() => {
  if (!props.stats) {
    return 0;
  }

  return (
    props.stats.worker_count + props.stats.running_count + props.stats.pending_count + props.stats.waiting_on_deps_count
  );
});

const taskCount = computed(
  () =>
    (props.stats?.running_count ?? 0) + (props.stats?.pending_count ?? 0) + (props.stats?.waiting_on_deps_count ?? 0),
);

const data = computed(() => {
  if (!props.stats) {
    return [];
  }

  return [
    {
      key: 'worker_count',
      label: t('admin.settings.queue.stats.worker_count'),
      value: props.stats.worker_count,
      percentage: total.value > 0 ? (props.stats.worker_count / total.value) * 100 : 0,
      color: 'bg-wp-state-ok-100',
    },
    {
      key: 'running_count',
      label: t('admin.settings.queue.stats.running_count'),
      value: props.stats.running_count,
      percentage: total.value > 0 ? (props.stats.running_count / total.value) * 100 : 100,
      color: 'bg-wp-state-info-100',
    },
    {
      key: 'pending_count',
      label: t('admin.settings.queue.stats.pending_count'),
      value: props.stats.pending_count,
      percentage: total.value > 0 ? (props.stats.pending_count / total.value) * 100 : 0,
      color: 'bg-wp-state-neutral-100',
    },
    {
      key: 'waiting_on_deps_count',
      label: t('admin.settings.queue.stats.waiting_on_deps_count'),
      value: props.stats.waiting_on_deps_count,
      percentage: total.value > 0 ? (props.stats.waiting_on_deps_count / total.value) * 100 : 0,
      color: 'bg-wp-error-100',
    },
  ];
});
</script>
