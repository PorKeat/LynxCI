<template>
  <div
    class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 rounded-xl border p-4 backdrop-blur dark:border-white/10"
  >
    <div v-if="steps.length === 0" class="text-wp-text-alt-100 flex flex-col items-center gap-2 py-10 text-sm">
      <Icon name="timeline" class="h-6 w-6" />
      {{ $t('repo.pipeline.timeline.empty') }}
    </div>

    <div v-else class="flex flex-col gap-5">
      <div class="text-wp-text-alt-100 flex items-center justify-between text-[10px] tabular-nums">
        <span>{{ durationAsNumber(0) }}</span>
        <span>{{ durationAsNumber(totalDuration * 1000) }}</span>
      </div>

      <div v-for="workflow in workflows" :key="workflow.id" class="flex flex-col gap-1">
        <div class="text-wp-text-alt-100 flex items-center gap-2 px-1 text-[11px] font-semibold">
          <PipelineStatusIcon :status="workflow.state" class="h-4! w-4!" />
          <span class="truncate">{{ workflow.name }}</span>
          <span class="ml-auto tabular-nums">{{ workflowProgress(workflow) }}</span>
        </div>

        <button
          v-for="step in workflow.children ?? []"
          :key="step.pid"
          type="button"
          class="hover:bg-wp-control-neutral-100/60 grid grid-cols-[minmax(6.5rem,10rem)_minmax(0,1fr)_4rem] items-center gap-2 rounded-lg px-1.5 py-1.5 text-left transition-colors dark:hover:bg-white/5"
          :class="{ 'bg-int-wp-primary-400/10 ring-int-wp-primary-400/20 ring-1': step.pid === selectedStepId }"
          @click="$emit('update:selectedStepId', step.pid)"
        >
          <span class="text-wp-text-100 truncate text-xs">{{ step.name }}</span>
          <span class="bg-wp-control-neutral-200/50 relative h-5 overflow-hidden rounded-full dark:bg-white/5">
            <span
              class="absolute top-1/2 h-2.5 -translate-y-1/2 rounded-full"
              :class="barClass(step.state)"
              :style="barStyle(step)"
            />
          </span>
          <span class="text-wp-text-alt-100 text-right text-[10px] tabular-nums">{{ durationLabel(step) }}</span>
        </button>
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed, ref } from 'vue';

import Icon from '~/components/atomic/Icon.vue';
import { pipelineStatusColors } from '~/components/repo/pipeline/pipeline-status';
import PipelineStatusIcon from '~/components/repo/pipeline/PipelineStatusIcon.vue';
import { useDate } from '~/compositions/useDate';
import { useInterval } from '~/compositions/useInterval';
import type { Pipeline, PipelineStep, PipelineStatus, PipelineWorkflow } from '~/lib/api/types';

const props = defineProps<{
  pipeline: Pipeline;
  selectedStepId?: number | null;
}>();

defineEmits<{
  (event: 'update:selectedStepId', selectedStepId: number): void;
}>();

const { durationAsNumber } = useDate();
const now = ref(Date.now() / 1000);

useInterval(() => {
  now.value = Date.now() / 1000;
}, 1000);

const workflows = computed(() => props.pipeline.workflows ?? []);
const steps = computed(() => workflows.value.flatMap((workflow) => workflow.children ?? []));

const startTime = computed(() => {
  const starts = steps.value.map((step) => step.started).filter((time): time is number => !!time);
  return starts.length > 0 ? Math.min(...starts) : props.pipeline.started || props.pipeline.created || now.value;
});

const totalDuration = computed(() => Math.max(1, (props.pipeline.finished || now.value) - startTime.value));

function barStyle(step: PipelineStep) {
  const start = step.started ?? startTime.value;
  const end = step.finished ?? (['running', 'started', 'pending'].includes(step.state) ? now.value : start);
  const left = Math.min(100, ((start - startTime.value) / totalDuration.value) * 100);
  const width = Math.max(1.5, ((end - start) / totalDuration.value) * 100);
  return {
    left: `${left}%`,
    width: `${Math.min(100 - left, width)}%`,
  };
}

function durationLabel(step: PipelineStep) {
  if (!step.started) {
    return '';
  }
  const end = step.finished ?? now.value;
  return durationAsNumber(Math.max(0, end - step.started) * 1000);
}

function workflowProgress(workflow: PipelineWorkflow) {
  const children = workflow.children ?? [];
  const done = children.filter((step) =>
    ['success', 'skipped', 'canceled', 'failure', 'error', 'killed'].includes(step.state),
  ).length;
  return `${done}/${children.length}`;
}

function barClass(status: PipelineStatus) {
  switch (pipelineStatusColors[status]) {
    case 'green':
      return 'bg-wp-state-ok-100';
    case 'red':
      return 'bg-wp-error-100';
    case 'blue':
      return 'bg-wp-state-info-100 animate-pulse';
    case 'orange':
      return 'bg-wp-state-warn-100';
    default:
      return 'bg-wp-state-neutral-100/50';
  }
}
</script>
