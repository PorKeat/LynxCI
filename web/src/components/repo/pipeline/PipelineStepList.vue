<template>
  <div class="text-wp-text-100 flex min-h-0 w-full grow flex-col gap-2 pb-2">
    <div
      v-if="workflows.length > 0"
      class="text-wp-text-alt-100 flex items-center justify-between gap-2 px-1 text-[11px] font-semibold tracking-wider uppercase"
    >
      <span>{{ singleWorkflow ? $t('repo.pipeline.steps_title') : $t('repo.pipeline.workflows_title') }}</span>
      <span>{{ $t('repo.pipeline.step_count', { count: totalSteps }) }}</span>
    </div>

    <div
      v-if="workflows.length === 0"
      class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 rounded-xl border p-4 text-sm backdrop-blur dark:border-white/10"
    >
      {{ $t('repo.pipeline.no_pipeline_steps') }}
    </div>

    <div class="relative min-h-0 w-full grow">
      <div class="flex flex-col gap-y-2 md:absolute md:top-0 md:right-0 md:left-0 md:h-full md:overflow-y-auto">
        <div
          v-for="workflow in workflows"
          :key="workflow.id"
          class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 flex flex-col gap-1 rounded-xl border p-2 backdrop-blur dark:border-white/10"
        >
          <div v-if="workflow.environ" class="flex flex-wrap justify-end gap-x-1 gap-y-2 px-1 pt-1 text-xs">
            <div v-for="(value, key) in workflow.environ" :key="key">
              <Badge :label="key" :value="value" />
            </div>
          </div>

          <button
            v-if="!singleWorkflow"
            type="button"
            :title="workflow.name"
            class="hover:bg-wp-control-neutral-100 flex w-full cursor-pointer items-center gap-2 rounded-lg px-1.5 py-1.5 text-left transition-colors dark:hover:bg-white/5"
            @click="workflowsCollapsed[workflow.id] = !workflowsCollapsed[workflow.id]"
          >
            <Icon
              name="chevron-right"
              class="text-wp-text-alt-100 h-4 w-4 shrink-0 transition-transform duration-150"
              :class="{ 'rotate-90 transform': !workflowsCollapsed[workflow.id] }"
            />
            <PipelineStatusIcon :status="workflow.state" class="h-4! w-4!" />
            <span class="truncate text-sm font-medium">{{ workflow.name }}</span>
            <span class="text-wp-text-alt-100 ml-auto flex items-center gap-2 text-[11px] tabular-nums">
              <span>{{ workflowProgress(workflow) }}</span>
              <PipelineStepDuration
                v-if="workflow.started !== workflow.finished"
                :workflow="workflow"
                class="text-wp-text-alt-100 ml-0! text-xs!"
              />
            </span>
          </button>
          <div v-else class="flex items-center gap-2 px-1.5 py-1">
            <PipelineStatusIcon :status="workflow.state" class="h-4! w-4!" />
            <span class="text-wp-text-alt-100 truncate text-xs font-medium">{{ workflow.name }}</span>
            <span class="text-wp-text-alt-100 ml-auto text-[11px] tabular-nums">
              {{ workflowProgress(workflow) }}
            </span>
          </div>

          <div
            class="transition-height overflow-hidden duration-150"
            :class="{ 'max-h-0': workflowsCollapsed[workflow.id], 'ml-0': singleWorkflow, 'ml-5': !singleWorkflow }"
          >
            <button
              v-for="step in workflow.children"
              ref="steps"
              :key="step.pid"
              :data-step-id="step.pid"
              type="button"
              :title="step.name"
              class="group/step flex w-full cursor-pointer items-center gap-2 rounded-lg border border-transparent p-2 text-left transition-colors"
              :class="
                selectedStepId === step.pid
                  ? 'bg-int-wp-primary-400/10 ring-int-wp-primary-400/25 ring-1'
                  : 'hover:bg-wp-control-neutral-100 dark:hover:bg-white/5'
              "
              @click="$emit('update:selectedStepId', step.pid)"
            >
              <PipelineStatusIcon
                :service="step.type === StepType.Service"
                :status="step.state"
                class="h-4! w-4! shrink-0"
              />
              <span class="text-wp-text-100 min-w-0 flex-1 truncate text-sm">{{ step.name }}</span>
              <span
                v-if="step.state === 'running'"
                class="bg-int-wp-primary-400 h-1.5 w-1.5 shrink-0 animate-pulse rounded-full"
              />
              <PipelineStepDuration :step="step" class="text-wp-text-alt-100 text-xs!" />
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed, nextTick, ref, toRef, useTemplateRef, watch } from 'vue';

import Badge from '~/components/atomic/Badge.vue';
import Icon from '~/components/atomic/Icon.vue';
import PipelineStatusIcon from '~/components/repo/pipeline/PipelineStatusIcon.vue';
import PipelineStepDuration from '~/components/repo/pipeline/PipelineStepDuration.vue';
import { StepType } from '~/lib/api/types';
import type { Pipeline, PipelineStatus, PipelineStep, PipelineWorkflow } from '~/lib/api/types';

const props = defineProps<{
  pipeline: Pipeline;
  selectedStepId?: number | null;
}>();

defineEmits<{
  (event: 'update:selectedStepId', selectedStepId: number): void;
}>();

const pipeline = toRef(props, 'pipeline');
const selectedStepId = toRef(props, 'selectedStepId');
const workflows = computed(() => pipeline.value.workflows ?? []);
const singleWorkflow = computed(() => workflows.value.length === 1);
const totalSteps = computed(() =>
  workflows.value.reduce((count, workflow) => count + (workflow.children?.length ?? 0), 0),
);

const finishedStates: Set<PipelineStatus> = new Set(['success', 'skipped', 'canceled', 'failure', 'error', 'killed']);

function workflowProgress(workflow: PipelineWorkflow): string {
  const steps = workflow.children ?? [];
  const finished = steps.filter((step) => finishedStates.has(step.state)).length;
  return `${finished}/${steps.length}`;
}

const workflowsCollapsed = ref<Record<PipelineStep['id'], boolean>>(
  workflows.value.length > 1
    ? workflows.value.reduce(
        (collapsed, workflow) => ({
          ...collapsed,
          [workflow.id]:
            ['success', 'skipped', 'blocked'].includes(workflow.state) &&
            !(workflow.children ?? []).some((child) => child.pid === selectedStepId.value),
        }),
        {},
      )
    : {},
);

const steps = useTemplateRef('steps');
watch(selectedStepId, async (newSelectedStepId, oldSelectedStepId) => {
  if (!oldSelectedStepId && newSelectedStepId) {
    await nextTick();
    const step = steps.value?.find((s) => s.dataset.stepId === newSelectedStepId.toString());
    if (step) {
      step.scrollIntoView({
        behavior: 'auto',
        block: 'start',
      });
    }
  }
});
</script>
