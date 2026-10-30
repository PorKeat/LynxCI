<template>
  <div class="flex min-h-[420px] w-full flex-col gap-2 pb-2">
    <div
      v-if="!hasSteps"
      class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 flex min-h-[320px] flex-col items-center justify-center gap-3 rounded-xl border p-6 text-center backdrop-blur dark:border-white/10"
    >
      <span
        class="border-wp-background-400/60 bg-wp-background-100 text-wp-text-alt-100 flex h-12 w-12 items-center justify-center rounded-xl border dark:border-white/10 dark:bg-white/5"
      >
        <Icon name="agent" class="h-6 w-6" />
      </span>
      <p class="text-wp-text-100 text-sm font-semibold">{{ $t('repo.pipeline.flow.title') }}</p>
      <p class="text-wp-text-alt-100 text-sm">{{ $t('repo.pipeline.flow.empty') }}</p>
    </div>

    <div
      v-else
      class="border-wp-background-400/70 bg-wp-background-200/40 dark:bg-wp-background-200/30 relative flex min-h-[360px] grow flex-col overflow-hidden rounded-xl border backdrop-blur dark:border-white/10"
    >
      <div
        class="pointer-events-none absolute inset-0 bg-[radial-gradient(ellipse_at_top_left,rgba(246,96,8,0.10),transparent_55%)]"
      />
      <div
        class="pointer-events-none absolute inset-0 bg-[radial-gradient(ellipse_at_bottom_right,rgba(246,96,8,0.06),transparent_55%)]"
      />

      <div
        class="border-wp-background-400/50 bg-wp-control-neutral-100/40 flex flex-wrap items-center gap-2 border-b px-3 py-2 dark:border-white/5 dark:bg-white/5"
      >
        <span
          class="bg-int-wp-primary-400/10 text-int-wp-primary-400 flex h-7 w-7 items-center justify-center rounded-lg"
        >
          <Icon name="agent" class="h-4 w-4" />
        </span>
        <span class="text-wp-text-100 text-sm font-semibold">{{ $t('repo.pipeline.flow.title') }}</span>
        <span class="text-wp-text-alt-100 text-[11px]">
          {{ $t('repo.pipeline.step_count', { count: stepCount }) }}
        </span>
        <span
          v-if="runningCount > 0"
          class="border-wp-state-ok-100/30 bg-wp-state-ok-100/10 text-wp-state-ok-100 inline-flex items-center gap-1.5 rounded-full border px-2 py-0.5 text-[10px] font-medium"
        >
          <span class="bg-wp-state-ok-100 h-1.5 w-1.5 animate-pulse rounded-full" />
          {{ $t('repo.pipeline.log_live') }}
        </span>
        <div class="ml-auto flex items-center gap-1">
          <button
            type="button"
            class="text-wp-text-alt-100 hover:bg-wp-control-neutral-100/80 hover:text-wp-text-100 flex h-7 w-7 items-center justify-center rounded-md transition-colors dark:hover:bg-white/10"
            :title="$t('repo.pipeline.flow.zoom_out')"
            :aria-label="$t('repo.pipeline.flow.zoom_out')"
            @click="setZoom(zoom - 0.1)"
          >
            <Icon name="minus" class="h-4 w-4" />
          </button>
          <span class="text-wp-text-alt-100 min-w-10 text-center text-[11px] tabular-nums">{{ zoomPercent }}</span>
          <button
            type="button"
            class="text-wp-text-alt-100 hover:bg-wp-control-neutral-100/80 hover:text-wp-text-100 flex h-7 w-7 items-center justify-center rounded-md transition-colors dark:hover:bg-white/10"
            :title="$t('repo.pipeline.flow.zoom_in')"
            :aria-label="$t('repo.pipeline.flow.zoom_in')"
            @click="setZoom(zoom + 0.1)"
          >
            <Icon name="plus" class="h-4 w-4" />
          </button>
          <button
            type="button"
            class="text-wp-text-alt-100 hover:bg-wp-control-neutral-100/80 hover:text-wp-text-100 flex h-7 w-7 items-center justify-center rounded-md transition-colors dark:hover:bg-white/10"
            :title="$t('repo.pipeline.flow.fit')"
            :aria-label="$t('repo.pipeline.flow.fit')"
            @click="fitToView"
          >
            <Icon name="fullscreen" class="h-4 w-4" />
          </button>
        </div>
      </div>

      <div ref="viewport" class="graph-viewport relative grow overflow-auto p-2">
        <div class="relative" :style="{ width: `${scaledWidth}px`, height: `${scaledHeight}px` }">
          <div
            class="absolute top-0 left-0 origin-top-left"
            :style="{ width: `${graph.width}px`, height: `${graph.height}px`, transform: `scale(${zoom})` }"
          >
            <svg
              class="pointer-events-none absolute inset-0 overflow-visible"
              :width="graph.width"
              :height="graph.height"
              aria-hidden="true"
            >
              <path
                v-for="edge in graph.edges"
                :key="edge.id"
                :d="edge.path"
                class="stroke-current"
                :class="[edgeClass(edge), { 'edge-running': edge.running }]"
                fill="none"
                stroke-linecap="round"
                stroke-width="1.6"
              />
              <circle
                v-for="edge in graph.edges"
                :key="`${edge.id}-target`"
                :cx="edge.x2"
                :cy="edge.y2"
                r="2.2"
                class="fill-current"
                :class="[edgeClass(edge), { 'edge-dot-running': edge.running }]"
              />
            </svg>

            <button
              v-for="node in graph.nodes"
              :key="node.id"
              type="button"
              :data-node-id="node.id"
              class="graph-node focus-visible:ring-int-wp-primary-400/60 absolute flex items-center gap-2 rounded-xl border px-2.5 text-left shadow-[0_12px_30px_-24px_rgba(0,0,0,0.8)] transition-[transform,box-shadow,border-color] duration-200 focus-visible:ring-2 focus-visible:outline-none"
              :class="[
                nodeClass(node),
                node.kind === 'step' ? 'cursor-pointer hover:-translate-y-0.5' : 'cursor-default',
              ]"
              :style="{
                width: `${node.width}px`,
                height: `${node.height}px`,
                left: `${node.x}px`,
                top: `${node.y}px`,
              }"
              :tabindex="node.kind === 'step' ? 0 : -1"
              :title="node.label"
              :aria-pressed="node.kind === 'step' ? node.step?.pid === selectedStepId : undefined"
              @click="selectNode(node)"
            >
              <span
                class="flex shrink-0 items-center justify-center rounded-lg"
                :class="[node.kind === 'step' ? 'h-8 w-8' : 'h-7 w-7', iconTileClass(node)]"
              >
                <Icon v-if="node.kind === 'start'" name="play" class="h-4 w-4" />
                <PipelineStatusIcon
                  v-else-if="node.kind === 'end'"
                  :status="pipeline.status"
                  class="h-4! w-4! [&_svg]:h-4 [&_svg]:w-4"
                />
                <Icon v-else :name="stepIcon(node.step)" class="h-4 w-4" />
              </span>
              <span class="min-w-0 flex-1">
                <span
                  class="text-wp-text-100 block truncate font-semibold"
                  :class="node.kind === 'step' ? 'text-sm' : 'text-xs'"
                >
                  {{ node.label }}
                </span>
                <span v-if="node.sublabel" class="text-wp-text-alt-100 block truncate text-[11px]">{{
                  node.sublabel
                }}</span>
              </span>
              <span
                v-if="node.kind === 'step'"
                class="bg-wp-text-alt-100/40 ring-wp-background-200/80 dark:ring-wp-background-200/60 absolute top-1/2 left-[-3px] h-1.5 w-1.5 -translate-y-1/2 rounded-full ring-2"
              />
              <span
                v-if="node.kind === 'step'"
                class="bg-wp-text-alt-100/40 ring-wp-background-200/80 dark:ring-wp-background-200/60 absolute top-1/2 right-[-3px] h-1.5 w-1.5 -translate-y-1/2 rounded-full ring-2"
              />
              <span
                v-if="node.kind === 'step'"
                class="h-2 w-2 shrink-0 rounded-full"
                :class="[statusDotClass(node.status), { 'animate-pulse': node.status === 'running' }]"
              />
            </button>
          </div>
        </div>
      </div>

      <div
        class="text-wp-text-alt-100 border-wp-background-400/50 bg-wp-background-200/60 dark:bg-wp-background-200/40 relative flex flex-wrap items-center gap-x-4 gap-y-1.5 border-t px-3 py-2 text-[11px] dark:border-white/10"
      >
        <span class="inline-flex items-center gap-1.5">
          <Icon name="manual-pipeline" class="h-3.5 w-3.5" />
          {{ $t('repo.pipeline.flow.hint') }}
        </span>
        <span class="ml-auto flex flex-wrap items-center gap-3">
          <span v-for="item in legendItems" :key="item.status" class="inline-flex items-center gap-1.5">
            <span class="h-1.5 w-1.5 rounded-full" :class="statusDotClass(item.status)" />
            {{ item.label }}
          </span>
        </span>
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed, nextTick, onMounted, ref, toRef, watch } from 'vue';
import { useI18n } from 'vue-i18n';

import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import { pipelineStatusColors } from '~/components/repo/pipeline/pipeline-status';
import PipelineStatusIcon from '~/components/repo/pipeline/PipelineStatusIcon.vue';
import { StepType } from '~/lib/api/types';
import type { Pipeline, PipelineStep, PipelineStatus, PipelineWorkflow } from '~/lib/api/types';

const props = defineProps<{
  pipeline: Pipeline;
  selectedStepId?: number | null;
}>();

const emit = defineEmits<{
  (event: 'update:selectedStepId', selectedStepId: number): void;
}>();

const pipeline = toRef(props, 'pipeline');
const selectedStepId = toRef(props, 'selectedStepId');
const viewport = ref<HTMLElement>();
const zoom = ref(1);

const START_ID = 'start';
const END_ID = 'end';
const STEP_WIDTH = 168;
const ENDPOINT_WIDTH = 96;
const NODE_HEIGHT = 64;
const COLUMN_GAP = 36;
const ROW_GAP = 14;
const PADDING = 16;

const { t } = useI18n();

const typeLabels: Record<string, string> = {
  [StepType.Clone]: t('repo.pipeline.step_types.clone'),
  [StepType.Commands]: t('repo.pipeline.step_types.commands'),
  [StepType.Plugin]: t('repo.pipeline.step_types.plugin'),
  [StepType.Service]: t('repo.pipeline.step_types.service'),
  [StepType.Cache]: t('repo.pipeline.step_types.cache'),
};

type Tone = 'green' | 'gray' | 'red' | 'blue' | 'orange';

interface GraphNode {
  id: string;
  kind: 'start' | 'step' | 'end';
  label: string;
  sublabel: string;
  status: PipelineStatus;
  step?: PipelineStep;
  order: number;
  layer: number;
  x: number;
  y: number;
  width: number;
  height: number;
}

interface GraphEdge {
  id: string;
  from: string;
  to: string;
  status: PipelineStatus;
  running: boolean;
  path: string;
  x2: number;
  y2: number;
}

const entries = computed(() => {
  const result: { step: PipelineStep; workflow: PipelineWorkflow; order: number }[] = [];
  (pipeline.value.workflows ?? []).forEach((workflow, workflowIndex) => {
    (workflow.children ?? []).forEach((step, stepIndex) => {
      result.push({ step, workflow, order: workflowIndex * 1000 + stepIndex });
    });
  });
  return result;
});

const hasSteps = computed(() => entries.value.length > 0);
const multiWorkflow = computed(() => (pipeline.value.workflows?.length ?? 0) > 1);
const stepCount = computed(() => entries.value.length);
const runningCount = computed(
  () => entries.value.filter(({ step }) => step.state === 'running' || step.state === 'started').length,
);
const legendItems = computed(() => [
  { status: 'success' as PipelineStatus, label: t('repo.pipeline.status.success') },
  { status: 'running' as PipelineStatus, label: t('repo.pipeline.status.running') },
  { status: 'pending' as PipelineStatus, label: t('repo.pipeline.status.pending') },
  { status: 'failure' as PipelineStatus, label: t('repo.pipeline.status.failure') },
]);

function stepIcon(step?: PipelineStep): IconNames {
  switch (step?.type) {
    case StepType.Clone:
      return 'repo';
    case StepType.Plugin:
      return 'puzzle';
    case StepType.Service:
      return 'settings';
    case StepType.Cache:
      return 'folder';
    default:
      return 'console';
  }
}

function stepSublabel(step: PipelineStep, workflow: PipelineWorkflow): string {
  const parts = [typeLabels[step.type ?? ''] ?? ''];
  if (multiWorkflow.value) {
    parts.unshift(workflow.name);
  }
  return parts.filter(Boolean).join(' · ');
}

function tone(status: PipelineStatus): Tone {
  return pipelineStatusColors[status];
}

function statusDotClass(status: PipelineStatus): string {
  switch (tone(status)) {
    case 'green':
      return 'bg-wp-state-ok-100';
    case 'red':
      return 'bg-wp-error-100';
    case 'blue':
      return 'bg-wp-state-info-100';
    case 'orange':
      return 'bg-wp-state-warn-100';
    default:
      return 'bg-wp-state-neutral-100';
  }
}

function iconTileClass(node: GraphNode): string {
  if (node.status === 'running' || node.status === 'started') {
    return 'bg-int-wp-primary-400/15 text-int-wp-primary-400';
  }
  switch (tone(node.status)) {
    case 'green':
      return 'bg-wp-state-ok-100/10 text-wp-state-ok-100';
    case 'red':
      return 'bg-wp-error-100/10 text-wp-error-100';
    case 'blue':
      return 'bg-wp-state-info-100/10 text-wp-state-info-100';
    case 'orange':
      return 'bg-wp-state-warn-100/10 text-wp-state-warn-100';
    default:
      return 'bg-wp-control-neutral-200/70 text-wp-text-alt-100 dark:bg-white/5';
  }
}

function nodeClass(node: GraphNode): string {
  if (node.kind === 'step' && node.step?.pid === selectedStepId.value) {
    return 'border-int-wp-primary-400/60 bg-wp-background-100 ring-2 ring-int-wp-primary-400/20 shadow-[0_18px_40px_-26px_rgba(246,96,8,0.8)] dark:bg-wp-background-200';
  }
  if (['pending', 'running', 'started'].includes(node.status)) {
    return 'border-int-wp-primary-400/40 bg-wp-background-200/85 shadow-[0_0_28px_-12px_rgba(246,96,8,0.75)] dark:bg-wp-background-200/70';
  }
  return 'border-wp-background-400/70 bg-wp-background-200/80 dark:border-white/10 dark:bg-wp-background-200/60';
}

function edgeClass(edge: GraphEdge): string {
  if (edge.running) {
    return 'text-int-wp-primary-400/70';
  }
  switch (tone(edge.status)) {
    case 'green':
      return 'text-wp-state-ok-100/50';
    case 'red':
      return 'text-wp-error-100/50';
    case 'blue':
      return 'text-wp-state-info-100/60';
    case 'orange':
      return 'text-wp-state-warn-100/60';
    default:
      return 'text-wp-text-alt-100/30';
  }
}

const graph = computed(() => {
  const nodes: GraphNode[] = [];
  const nodeById = new Map<string, GraphNode>();
  const stepNodes = new Map<number, GraphNode>();

  const start: GraphNode = {
    id: START_ID,
    kind: 'start',
    label: t('repo.pipeline.flow.start'),
    sublabel: '',
    status: pipeline.value.status,
    order: -1,
    layer: 0,
    x: 0,
    y: 0,
    width: ENDPOINT_WIDTH,
    height: NODE_HEIGHT,
  };
  nodes.push(start);
  nodeById.set(start.id, start);

  entries.value.forEach(({ step, workflow, order }) => {
    const node: GraphNode = {
      id: `step-${step.pid}`,
      kind: 'step',
      label: step.name,
      sublabel: stepSublabel(step, workflow),
      status: step.state,
      step,
      order,
      layer: 0,
      x: 0,
      y: 0,
      width: STEP_WIDTH,
      height: NODE_HEIGHT,
    };
    nodes.push(node);
    nodeById.set(node.id, node);
    stepNodes.set(step.pid, node);
  });

  const end: GraphNode = {
    id: END_ID,
    kind: 'end',
    label: t('repo.pipeline.flow.done'),
    sublabel: '',
    status: pipeline.value.status,
    order: Number.MAX_SAFE_INTEGER,
    layer: 0,
    x: 0,
    y: 0,
    width: ENDPOINT_WIDTH,
    height: NODE_HEIGHT,
  };
  nodes.push(end);
  nodeById.set(end.id, end);

  const edges = new Map<string, { from: string; to: string }>();
  const addEdge = (from: string, to: string) => {
    if (from !== to) {
      edges.set(`${from}->${to}`, { from, to });
    }
  };

  const byWorkflow = new Map<number, Map<string, PipelineStep>>();
  (pipeline.value.workflows ?? []).forEach((workflow) => {
    const byName = new Map<string, PipelineStep>();
    (workflow.children ?? []).forEach((step) => {
      if (!byName.has(step.name)) {
        byName.set(step.name, step);
      }
    });
    byWorkflow.set(workflow.pid, byName);
  });

  (pipeline.value.workflows ?? []).forEach((workflow) => {
    const workflowSteps = workflow.children ?? [];
    const chain = workflowSteps.filter((step) => step.type !== StepType.Service);
    chain.forEach((step, index) => {
      const dependencies = (step.depends_on ?? []).filter(Boolean);
      if (dependencies.length > 0) {
        dependencies.forEach((dependency) => {
          const dependencyStep = byWorkflow.get(workflow.pid)?.get(dependency);
          if (dependencyStep) {
            addEdge(`step-${dependencyStep.pid}`, `step-${step.pid}`);
          }
        });
      } else if (index > 0) {
        addEdge(`step-${chain[index - 1].pid}`, `step-${step.pid}`);
      }
    });

    (workflow.depends_on ?? []).forEach((dependencyName) => {
      const dependencyWorkflow = (pipeline.value.workflows ?? []).find(
        (candidate) => candidate.name === dependencyName,
      );
      const dependencySteps = dependencyWorkflow?.children ?? [];
      const lastDependency =
        [...dependencySteps].reverse().find((step) => step.type !== StepType.Service) ?? dependencySteps.at(-1);
      const firstStep = chain[0] ?? workflowSteps[0];
      if (lastDependency && firstStep) {
        addEdge(`step-${lastDependency.pid}`, `step-${firstStep.pid}`);
      }
    });
  });

  const incoming = new Map<string, number>();
  const outgoing = new Map<string, number>();
  const resetDegrees = () => {
    incoming.clear();
    outgoing.clear();
    nodes.forEach((node) => {
      incoming.set(node.id, 0);
      outgoing.set(node.id, 0);
    });
    edges.forEach(({ from, to }) => {
      outgoing.set(from, (outgoing.get(from) ?? 0) + 1);
      incoming.set(to, (incoming.get(to) ?? 0) + 1);
    });
  };

  resetDegrees();
  if (stepNodes.size === 0) {
    addEdge(START_ID, END_ID);
  } else {
    stepNodes.forEach((node) => {
      if ((incoming.get(node.id) ?? 0) === 0) {
        addEdge(START_ID, node.id);
      }
      if ((outgoing.get(node.id) ?? 0) === 0) {
        addEdge(node.id, END_ID);
      }
    });
  }
  resetDegrees();

  const adjacency = new Map<string, string[]>();
  nodes.forEach((node) => adjacency.set(node.id, []));
  edges.forEach(({ from, to }) => adjacency.get(from)?.push(to));

  const layers = new Map<string, number>();
  layers.set(START_ID, 0);
  const queue = [START_ID];
  const inDegree = new Map(incoming);
  while (queue.length > 0) {
    const current = queue.shift()!;
    for (const next of adjacency.get(current) ?? []) {
      layers.set(next, Math.max(layers.get(next) ?? 0, (layers.get(current) ?? 0) + 1));
      inDegree.set(next, (inDegree.get(next) ?? 1) - 1);
      if ((inDegree.get(next) ?? 0) <= 0) {
        queue.push(next);
      }
    }
  }
  nodes.forEach((node) => {
    node.layer = layers.get(node.id) ?? 1;
  });

  const columns: GraphNode[][] = [];
  nodes.forEach((node) => {
    if (!columns[node.layer]) {
      columns[node.layer] = [];
    }
    columns[node.layer].push(node);
  });
  columns.forEach((column) => column.sort((a, b) => a.order - b.order));

  const columnWidths = columns.map((column) => Math.max(...column.map((node) => node.width)));
  const rowCount = Math.max(...columns.map((column) => column.length), 1);
  const height = PADDING * 2 + rowCount * NODE_HEIGHT + Math.max(0, rowCount - 1) * ROW_GAP;

  let x = PADDING;
  columns.forEach((column, columnIndex) => {
    const columnHeight = column.length * NODE_HEIGHT + Math.max(0, column.length - 1) * ROW_GAP;
    column.forEach((node, rowIndex) => {
      node.x = x;
      node.y = (height - columnHeight) / 2 + rowIndex * (NODE_HEIGHT + ROW_GAP);
    });
    x += (columnWidths[columnIndex] ?? STEP_WIDTH) + COLUMN_GAP;
  });
  const width = x - COLUMN_GAP + PADDING;

  const edgeList: GraphEdge[] = [...edges.values()].map(({ from, to }) => {
    const source = nodeById.get(from)!;
    const target = nodeById.get(to)!;
    const x1 = source.x + source.width;
    const y1 = source.y + NODE_HEIGHT / 2;
    const x2 = target.x;
    const y2 = target.y + NODE_HEIGHT / 2;
    const dx = Math.max(20, (x2 - x1) / 2);

    return {
      id: `${from}->${to}`,
      from,
      to,
      status: source.status,
      running:
        ['pending', 'running', 'started'].includes(source.status) ||
        ['pending', 'running', 'started'].includes(target.status),
      path: `M ${x1} ${y1} C ${x1 + dx} ${y1}, ${x2 - dx} ${y2}, ${x2} ${y2}`,
      x2,
      y2,
    };
  });

  return { nodes, edges: edgeList, width, height };
});

const zoomPercent = computed(() => `${Math.round(zoom.value * 100)}%`);
const scaledWidth = computed(() => graph.value.width * zoom.value);
const scaledHeight = computed(() => graph.value.height * zoom.value);

function selectNode(node: GraphNode) {
  if (node.kind === 'step' && node.step) {
    emit('update:selectedStepId', node.step.pid);
  }
}

function setZoom(next: number) {
  zoom.value = Math.min(1.4, Math.max(0.6, Math.round(next * 10) / 10));
  void nextTick(scrollToSelected);
}

function fitToView() {
  const available = viewport.value?.clientWidth;
  if (!available || graph.value.width === 0) {
    return;
  }
  zoom.value = Math.min(1.1, Math.max(0.6, (available - 28) / graph.value.width));
  void nextTick(scrollToSelected);
}

async function scrollToSelected() {
  const stepId = selectedStepId.value;
  if (stepId === null || stepId === undefined) {
    return;
  }
  await nextTick();
  const element = viewport.value?.querySelector<HTMLElement>(`[data-node-id="step-${stepId}"]`);
  if (!element || !viewport.value) {
    return;
  }
  const left = (element.offsetLeft + element.clientWidth / 2) * zoom.value - viewport.value.clientWidth / 2;
  const top = (element.offsetTop + element.clientHeight / 2) * zoom.value - viewport.value.clientHeight / 2;
  viewport.value.scrollTo({
    left: Math.max(0, left),
    top: Math.max(0, top),
    behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth',
  });
}

watch(selectedStepId, () => {
  void scrollToSelected();
});

onMounted(async () => {
  await nextTick();
  fitToView();
  await scrollToSelected();
});
</script>

<style scoped>
.graph-viewport {
  background-image: radial-gradient(circle, rgba(15, 23, 42, 0.12) 1px, transparent 1px);
  background-size: 18px 18px;
}

:global(.dark) .graph-viewport {
  background-image: radial-gradient(circle, rgba(255, 255, 255, 0.08) 1px, transparent 1px);
}

.edge-running {
  stroke-dasharray: 6 7;
  animation: edge-dash 1.1s linear infinite;
}

.graph-node {
  animation: node-in 260ms ease-out both;
}

@keyframes node-in {
  from {
    opacity: 0;
  }

  to {
    opacity: 1;
  }
}

.edge-dot-running {
  animation: edge-dot 1.4s ease-in-out infinite;
}

@keyframes edge-dot {
  50% {
    opacity: 0.35;
  }
}

@keyframes edge-dash {
  to {
    stroke-dashoffset: -26;
  }
}

@media (prefers-reduced-motion: reduce) {
  .graph-node {
    transition: none;
    animation: none;
  }

  .edge-running,
  .edge-dot-running {
    animation: none;
  }
}
</style>
