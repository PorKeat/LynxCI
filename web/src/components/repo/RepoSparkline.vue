<template>
  <div
    v-if="runs.length > 0"
    class="flex h-7 items-stretch gap-1.5"
    role="img"
    :aria-label="$t('repo.cockpit.recent_results')"
  >
    <span
      v-for="run in runs"
      :key="run.id"
      class="min-w-[3px] flex-1 rounded-md ring-1 ring-black/5 transition-[filter,opacity] hover:brightness-110 dark:ring-white/10"
      :class="barClass(run.status)"
      :title="`#${run.number} · ${statusLabel(run.status)}`"
    />
  </div>
  <div v-else class="text-wp-text-alt-100 flex h-7 items-center text-xs">
    {{ $t('repo.cockpit.no_runs') }}
  </div>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import { pipelineStatusColors } from '~/components/repo/pipeline/pipeline-status';
import type { Pipeline, PipelineStatus } from '~/lib/api/types';

const props = defineProps<{
  pipelines: Pipeline[];
}>();

const { t } = useI18n();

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

const runs = computed(() =>
  [...props.pipelines]
    .slice(0, 20)
    .reverse()
    .map((pipeline) => ({
      id: pipeline.id,
      number: pipeline.number,
      status: pipeline.status,
    })),
);

function statusLabel(status: PipelineStatus) {
  return statusLabels[status];
}

function barClass(status: PipelineStatus) {
  switch (pipelineStatusColors[status]) {
    case 'green':
      return 'bg-wp-state-ok-100';
    case 'red':
      return 'bg-wp-error-100';
    case 'blue':
      return 'bg-wp-state-info-100';
    case 'orange':
      return 'bg-wp-state-warn-100';
    default:
      return 'bg-wp-state-neutral-100/60';
  }
}
</script>
