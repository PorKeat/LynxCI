<template>
  <div class="flex flex-col gap-4">
    <section class="grid gap-3 xl:grid-cols-[minmax(0,1.6fr)_minmax(0,1fr)]">
      <div
        class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 relative overflow-hidden rounded-2xl border p-5 backdrop-blur dark:border-white/10"
      >
        <div
          class="bg-int-wp-primary-400/10 pointer-events-none absolute -top-20 left-1/3 h-48 w-72 rounded-full blur-3xl"
        />
        <div class="relative flex flex-wrap items-start justify-between gap-4">
          <div>
            <div
              class="text-wp-text-alt-100 flex items-center gap-2 text-[10px] font-semibold tracking-wider uppercase"
            >
              <Icon name="pulse" class="text-int-wp-primary-400 h-3.5 w-3.5" />
              {{ $t('repo.cockpit.health') }}
            </div>
            <div class="mt-2 flex items-end gap-2">
              <span class="text-wp-text-100 text-4xl font-semibold tracking-tight tabular-nums">
                {{ successRate === null ? $t('repo.cockpit.no_data') : `${successRate}%` }}
              </span>
              <span class="text-wp-text-alt-100 pb-1 text-xs">{{ $t('repo.cockpit.success_rate') }}</span>
            </div>
            <p class="text-wp-text-alt-100 mt-1 text-xs">
              {{ $t('repo.cockpit.success_rate_desc', { count: finishedRuns.length }) }}
            </p>
          </div>

          <div class="flex flex-wrap gap-2">
            <Button
              v-if="repoPermissions!.push"
              color="primary"
              start-icon="manual-pipeline"
              :text="$t('repo.manual_pipeline.trigger')"
              :to="{ name: 'repo-manual' }"
            />
            <Button
              v-if="lastPipelineRoute"
              color="glass"
              start-icon="console"
              :text="$t('repo.cockpit.view_logs')"
              :to="lastPipelineRoute"
            />
          </div>
        </div>

        <div class="relative mt-5 flex items-end gap-4">
          <RepoSparkline :pipelines="runs" class="min-w-0 flex-1" />
          <div class="text-wp-text-alt-100 shrink-0 text-right text-[11px]">
            <div>{{ $t('repo.cockpit.last_run') }}</div>
            <div class="text-wp-text-100 mt-0.5 font-medium">{{ since ?? $t('repo.cockpit.no_runs') }}</div>
          </div>
        </div>
      </div>

      <div class="grid grid-cols-2 gap-3 sm:grid-cols-3 xl:grid-cols-1">
        <div
          v-for="metric in metrics"
          :key="metric.label"
          class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 rounded-xl border p-4 backdrop-blur dark:border-white/10"
        >
          <div
            class="text-wp-text-alt-100 flex items-center gap-1.5 text-[10px] font-semibold tracking-wider uppercase"
          >
            <Icon :name="metric.icon" class="h-3.5 w-3.5" />
            {{ metric.label }}
          </div>
          <div class="text-wp-text-100 mt-2 text-xl font-semibold tabular-nums">{{ metric.value }}</div>
        </div>
      </div>
    </section>

    <section class="flex flex-col gap-3">
      <div class="flex flex-wrap items-end justify-between gap-2">
        <div>
          <h2 class="text-wp-text-100 text-lg font-semibold tracking-tight">
            {{ $t('repo.cockpit.pipeline_history') }}
          </h2>
          <p class="text-wp-text-alt-100 text-sm">{{ $t('repo.cockpit.pipeline_history_desc') }}</p>
        </div>
        <span
          class="border-wp-background-400/60 bg-wp-background-100/60 text-wp-text-alt-100 rounded-full border px-2.5 py-0.5 text-[11px] font-medium dark:border-white/10 dark:bg-white/5"
        >
          {{ $t('repo.cockpit.pipeline_count', { count: runs.length }) }}
        </span>
      </div>
      <PipelineList :pipelines="pipelines" />
    </section>
  </div>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import PipelineList from '~/components/repo/pipeline/PipelineList.vue';
import RepoSparkline from '~/components/repo/RepoSparkline.vue';
import { useDate } from '~/compositions/useDate';
import { requiredInject } from '~/compositions/useInjectProvide';
import usePipeline from '~/compositions/usePipeline';
import { useWPTitle } from '~/compositions/useWPTitle';
import type { PipelineStatus } from '~/lib/api/types';

const repo = requiredInject('repo');
const repoPermissions = requiredInject('repo-permissions');
const pipelines = requiredInject('pipelines');
const { t } = useI18n();
const { durationAsNumber } = useDate();

const runs = computed(() => pipelines.value ?? []);
const lastPipeline = computed(() => runs.value[0]);
const lastPipelineRoute = computed(() =>
  lastPipeline.value
    ? { name: 'repo-pipeline', params: { repoId: repo.value.id, pipelineId: lastPipeline.value.number } }
    : undefined,
);
const { since } = usePipeline(lastPipeline);

const finishedStatuses = new Set<PipelineStatus>(['success', 'failure', 'error', 'killed', 'canceled', 'declined']);
const finishedRuns = computed(() => runs.value.filter((pipeline) => finishedStatuses.has(pipeline.status)));
const successRate = computed(() => {
  if (finishedRuns.value.length === 0) {
    return null;
  }
  const successes = finishedRuns.value.filter((pipeline) => pipeline.status === 'success').length;
  return Math.round((successes / finishedRuns.value.length) * 100);
});

const averageDuration = computed(() => {
  const durations = finishedRuns.value
    .filter((pipeline) => pipeline.started && pipeline.finished)
    .map((pipeline) => pipeline.finished - pipeline.started);
  if (durations.length === 0) {
    return '—';
  }
  return durationAsNumber((durations.reduce((sum, duration) => sum + duration, 0) / durations.length) * 1000);
});

const statusLabels: Record<PipelineStatus, string> = {
  blocked: t('repo.pipeline.status.blocked'),
  declined: t('repo.pipeline.status.declined'),
  error: t('repo.pipeline.status.error'),
  failure: t('repo.pipeline.status.failure'),
  killed: t('repo.pipeline.status.killed'),
  pending: t('repo.pipeline.status.pending'),
  running: t('repo.pipeline.status.running'),
  skipped: t('repo.pipeline.status.skipped'),
  canceled: t('repo.pipeline.status.canceled'),
  started: t('repo.pipeline.status.started'),
  success: t('repo.pipeline.status.success'),
};

const metrics = computed<{ label: string; value: string | number; icon: IconNames }[]>(() => [
  {
    label: t('repo.cockpit.average_duration'),
    value: averageDuration.value,
    icon: 'duration',
  },
  {
    label: t('repo.cockpit.total_runs'),
    value: runs.value.length,
    icon: 'tray-full',
  },
  {
    label: t('repo.cockpit.last_result'),
    value: lastPipeline.value ? statusLabels[lastPipeline.value.status] : '—',
    icon: 'pulse',
  },
]);

useWPTitle(computed(() => [t('repo.activity'), repo.value.full_name]));
</script>
