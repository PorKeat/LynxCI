<template>
  <div
    v-if="pipeline"
    class="fixed top-0 left-0 flex h-full w-full flex-col pt-10 md:pt-0"
    :class="{
      'md:absolute': !fullscreen,
    }"
  >
    <div
      class="code-box-log flex grow flex-col overflow-hidden p-0! md:mt-0"
      :class="{
        'md:rounded-md!': !fullscreen,
      }"
      @mouseover="showActions = true"
      @mouseleave="showActions = false"
    >
      <div
        class="bg-wp-code-100/95 fixed top-0 left-0 z-10 flex w-full flex-row items-center gap-2 px-4 py-2 backdrop-blur md:relative md:top-auto md:left-auto"
      >
        <span
          class="bg-wp-background-100/10 text-wp-code-text-100 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg"
        >
          <PipelineStatusIcon v-if="step" :status="step.state" class="[&_svg]:h-4 [&_svg]:w-4" />
          <Icon v-else name="console" class="h-4 w-4" />
        </span>

        <div class="min-w-0">
          <div class="text-wp-code-text-100 flex min-w-0 items-center gap-2">
            <span class="truncate text-sm font-semibold">{{ step?.name ?? $t('repo.pipeline.log_title') }}</span>
            <span
              v-if="isRunning && streamState === 'live'"
              class="border-int-wp-state-ok-dark-100/30 bg-int-wp-state-ok-dark-100/10 text-int-wp-state-ok-dark-100 inline-flex shrink-0 items-center gap-1.5 rounded-full border px-2 py-0.5 text-[10px] font-medium"
            >
              <span class="log-live-dot bg-int-wp-state-ok-dark-100 h-1.5 w-1.5 rounded-full" />
              {{ $t('repo.pipeline.log_live') }}
            </span>
            <span
              v-else-if="streamState === 'reconnecting'"
              class="border-int-wp-state-warn-100/30 bg-int-wp-state-warn-100/10 text-int-wp-state-warn-100 inline-flex shrink-0 items-center gap-1.5 rounded-full border px-2 py-0.5 text-[10px] font-medium"
            >
              {{ $t('repo.pipeline.log_reconnecting') }}
            </span>
          </div>
          <div class="text-wp-code-text-alt-100 truncate text-[11px]">
            {{ stepTypeLabel || $t('repo.pipeline.log_title') }}
          </div>
        </div>

        <div class="ml-auto flex flex-row items-center gap-x-2">
          <IconButton
            :title="fullscreen ? $t('exit_fullscreen') : $t('fullscreen')"
            class="hidden! hover:bg-white/10! md:flex!"
            :icon="fullscreen ? 'exit-fullscreen' : 'fullscreen'"
            @click="fullscreen = !fullscreen"
          />
          <IconButton
            v-if="step?.finished !== undefined && hasLogs"
            :title="$t('repo.pipeline.actions.log_download')"
            class="hover:bg-white/10!"
            icon="download"
            :href="logDownloadUrl"
          />
          <IconButton
            v-if="step?.finished !== undefined && hasLogs && hasPushPermission"
            :title="$t('repo.pipeline.actions.log_delete')"
            class="hover:bg-white/10!"
            icon="trash"
            @click="deleteLogs"
          />
          <IconButton
            v-if="step?.finished === undefined"
            :title="
              autoScroll ? $t('repo.pipeline.actions.log_auto_scroll_off') : $t('repo.pipeline.actions.log_auto_scroll')
            "
            class="hover:bg-white/10!"
            :icon="autoScroll ? 'auto-scroll' : 'auto-scroll-off'"
            @click="autoScroll = !autoScroll"
          />
          <template v-if="hasGroupedLogs">
            <div class="border-wp-background-400 dark:border-wp-background-100 mx-1 h-5 border-l" />
            <IconButton
              :title="$t('repo.pipeline.actions.expand_all')"
              class="hover:bg-white/10!"
              icon="expand-all"
              @click="expandAll"
            />
            <IconButton
              :title="$t('repo.pipeline.actions.collapse_all')"
              class="hover:bg-white/10!"
              icon="collapse-all"
              @click="collapseAll"
            />
          </template>
          <IconButton class="hover:bg-white/10! md:hidden!" icon="close" @click="$emit('update:stepId', null)" />
        </div>
      </div>

      <div
        v-if="hasLogs"
        class="bg-wp-code-100/70 flex flex-wrap items-center gap-2 border-b border-white/5 px-4 py-1.5"
      >
        <div class="relative min-w-0 flex-1 sm:max-w-xs">
          <Icon
            name="search"
            class="text-wp-code-text-alt-100 pointer-events-none absolute top-1/2 left-2.5 h-4 w-4 -translate-y-1/2"
          />
          <input
            v-model="searchQuery"
            type="search"
            class="bg-wp-background-100/10 text-wp-code-text-100 placeholder:text-wp-code-text-alt-100 focus:border-int-wp-primary-400/60 h-8 w-full rounded-lg border border-white/10 pr-2 pl-8 text-xs outline-none"
            :placeholder="$t('repo.pipeline.log_search_placeholder')"
            :aria-label="$t('repo.pipeline.log_search_placeholder')"
            @keydown.enter.prevent="nextMatch"
          />
        </div>
        <span v-if="searchQuery" class="text-wp-code-text-alt-100 text-[10px] tabular-nums">{{ matchLabel }}</span>
        <IconButton
          v-if="errorCount > 0"
          :title="$t('repo.pipeline.log_jump_error')"
          class="hover:bg-white/10!"
          icon="alert"
          @click="jumpToFirstError"
        />
      </div>

      <div
        v-show="hasLogs && loadedLogs && (log?.length || 0) > 0"
        ref="consoleElement"
        class="grid w-full max-w-full grow scroll-pt-8 auto-rows-min grid-cols-[min-content_minmax(0,1fr)_min-content] overflow-x-hidden overflow-y-auto p-4 text-xs md:text-sm"
      >
        <div v-for="group in groupedLogs" :key="group.id" class="contents">
          <div
            v-if="group.isActualCommand && group.command"
            class="sticky -top-4 z-10 col-span-3 grid cursor-pointer grid-cols-subgrid rounded-sm font-mono shadow-xs"
            :class="[group.command.number === selectedLineNumber ? 'bg-blue-900 dark:bg-blue-800' : 'bg-wp-code-100']"
            @click="toggleGroup(group.id)"
          >
            <a
              :id="`L${group.command.number}`"
              :href="`#L${group.command.number}`"
              class="text-wp-code-text-alt-100 pr-6 pl-2 text-right whitespace-nowrap select-none"
              :class="{ underline: group.command.number === selectedLineNumber }"
              @click.stop
            >
              {{ group.command.number }}
            </a>
            <div class="flex min-w-0 items-center">
              <Icon
                name="chevron-right"
                class="mr-1 size-4 shrink-0 transition-transform"
                :class="{
                  'rotate-90': !collapsedCommands.has(group.id),
                  invisible: group.lines.length === 0,
                }"
              />
              <span class="flex-1 truncate" :title="group.command.rawText?.trim().slice(commandMarker.length).trim()">
                <span class="text-[0px] whitespace-pre" aria-hidden="true" v-text="commandMarker" />
                <!-- eslint-disable vue/no-v-html -->
                <span v-html="group.command.text?.substring(3)" />
              </span>
            </div>
            <span class="text-wp-code-text-alt-100 pr-1 text-right whitespace-nowrap select-none">
              {{ formatTime(group.command.time) }}
            </span>
          </div>

          <template v-if="!collapsedCommands.has(group.id)">
            <!-- eslint-disable vue/valid-v-memo -->
            <div
              v-for="line in group.lines"
              :key="line.index"
              v-memo="[line, selectedLineNumber, searchMatchNumbers]"
              class="log-row font-mono"
            >
              <a
                :id="`L${line.number}`"
                :href="`#L${line.number}`"
                class="text-wp-code-text-alt-100 pr-6 pl-2 text-right whitespace-nowrap select-none"
                :class="{
                  'bg-red-600/40 dark:bg-red-500/40': line.type === 'error',
                  'bg-yellow-600/40 dark:bg-yellow-500/40': line.type === 'warning',
                  'bg-blue-600/30 dark:bg-blue-500/40': line.number === selectedLineNumber,
                  underline: line.number === selectedLineNumber,
                }"
              >
                {{ line.number }}
              </a>
              <!-- eslint-disable vue/no-v-html -->
              <span
                class="wrap-break-words align-top whitespace-pre-wrap"
                :class="{
                  'bg-red-600/40 dark:bg-red-500/40': line.type === 'error',
                  'bg-yellow-600/40 dark:bg-yellow-500/40': line.type === 'warning',
                  'bg-amber-400/10 dark:bg-amber-300/10': searchMatchNumbers.has(line.number),
                  'bg-blue-600/30 dark:bg-blue-500/40': line.number === selectedLineNumber,
                }"
                v-html="line.text"
              />
              <!-- eslint-enable vue/no-v-html -->
              <span
                class="text-wp-code-text-alt-100 pr-1 text-right whitespace-nowrap select-none"
                :class="{
                  'bg-red-600/40 dark:bg-red-500/40': line.type === 'error',
                  'bg-yellow-600/40 dark:bg-yellow-500/40': line.type === 'warning',
                  'bg-blue-600/30 dark:bg-blue-500/40': line.number === selectedLineNumber,
                }"
              >
                {{ formatTime(line.time) }}
              </span>
            </div>
            <!-- eslint-enable vue/valid-v-memo -->
          </template>
        </div>
      </div>

      <div class="text-wp-text-alt-100 m-auto text-xl">
        <span v-if="step?.state === 'canceled'">{{ $t('repo.pipeline.actions.canceled') }}</span>
        <span v-else-if="step?.state === 'skipped'">{{ $t('repo.pipeline.actions.skipped') }}</span>
        <span v-else-if="!step?.started">{{ $t('repo.pipeline.step_not_started') }}</span>
        <div v-else-if="!loadedLogs" class="flex items-center gap-2">
          <Icon name="spinner" class="h-5 w-5 animate-spin" />
          {{ $t('repo.pipeline.loading') }}
        </div>
        <div v-else-if="log?.length === 0">{{ $t('repo.pipeline.no_logs') }}</div>
      </div>

      <div
        v-if="step?.finished !== undefined"
        class="text-md bg-wp-code-100 text-wp-code-text-100 flex w-full items-center gap-2 p-4 font-bold"
      >
        <PipelineStatusIcon :status="step.state" class="shrink-0 [&_svg]:h-6 [&_svg]:w-6" />
        <span v-if="step?.error">{{ step.error }}</span>
        <span v-else>{{ $t('repo.pipeline.exit_code', { exitCode: step.exit_code }) }}</span>
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import '~/style/console.css';

import { useStorage } from '@vueuse/core';
import { AnsiUp } from 'ansi_up';
import { decode } from 'js-base64';
import { computed, nextTick, onBeforeUnmount, onMounted, ref, toRef, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';

import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import PipelineStatusIcon from '~/components/repo/pipeline/PipelineStatusIcon.vue';
import useApiClient from '~/compositions/useApiClient';
import useConfig from '~/compositions/useConfig';
import { requiredInject } from '~/compositions/useInjectProvide';
import useNotifications from '~/compositions/useNotifications';
import useUserConfig from '~/compositions/useUserConfig';
import { StepType } from '~/lib/api/types';
import type { Pipeline, PipelineStep, PipelineWorkflow } from '~/lib/api/types';
import { debounce } from '~/lib/utils';

interface LogLine {
  index: number;
  number: number;
  text?: string;
  rawText?: string;
  time?: number;
  type: 'error' | 'warning' | null;
}

interface LogBlock {
  command: LogLine | null;
  lines: LogLine[];
  id: number;
  isActualCommand: boolean;
}

const props = defineProps<{
  pipeline: Pipeline;
  stepId: number;
}>();

defineEmits<{
  (event: 'update:stepId', stepId: number | null): true;
}>();

const notifications = useNotifications();
const i18n = useI18n();
const { userConfig } = useUserConfig();
const pipeline = toRef(props, 'pipeline');
const stepId = toRef(props, 'stepId');
const repo = requiredInject('repo');
const repoPermissions = requiredInject('repo-permissions');
const apiClient = useApiClient();
const route = useRoute();

const config = useConfig();

const loadedStepSlug = ref<string>();
const stepSlug = computed(() => `${repo?.value.owner} - ${repo?.value.name} - ${pipeline.value.id} - ${stepId.value}`);
const step = computed(() => pipeline.value && findStep(pipeline.value.workflows || [], stepId.value));
const stream = ref<EventSource>();
const log = ref<LogLine[]>();
const consoleElement = ref<Element>();
const fullscreen = ref(false);
const logDownloadUrl = computed(
  () => `${config.rootPath}/api/repos/${repo.value.id}/logs/${pipeline.value.number}/${step.value?.id}/download`,
);

const loadedLogs = computed(() => !!log.value);
const hasLogs = computed(
  () =>
    // we do not have logs for skipped/canceled steps
    repo?.value && pipeline.value && step.value && step.value.state !== 'skipped' && step.value.state !== 'canceled',
);
const autoScroll = useStorage('lynx-ci:log-auto-scroll', true);
const showActions = ref(false);
const ansiUp = ref(new AnsiUp());
ansiUp.value.use_classes = true;
const logBuffer = ref<LogLine[]>([]);

const maxLineCount = config.maxPipelineLogLineCount; // TODO(2653): implement lazy-loading support
const hasPushPermission = computed(() => repoPermissions?.value?.push);
const streamState = ref<'live' | 'reconnecting'>('live');
const isRunning = computed(() => step.value?.state === 'running' || step.value?.state === 'pending');
const selectedLineNumber = computed(() => {
  if (!route.hash.startsWith('#L')) {
    return -1;
  }
  const value = Number.parseInt(route.hash.substring(2), 10);
  return Number.isNaN(value) ? -1 : value;
});
const searchQuery = ref('');
const matchIndex = ref(0);
const emptyMatches = new Set<number>();
const searchMatches = computed(() => {
  const query = searchQuery.value.trim().toLowerCase();
  if (!query) {
    return [];
  }
  return (log.value ?? []).filter((line) => (line.rawText ?? '').toLowerCase().includes(query));
});
const searchMatchNumbers = computed(() =>
  searchQuery.value.trim() ? new Set(searchMatches.value.map((line) => line.number)) : emptyMatches,
);
const matchLabel = computed(() =>
  searchMatches.value.length === 0 ? '0' : `${matchIndex.value + 1}/${searchMatches.value.length}`,
);
const errorLines = computed(() => (log.value ?? []).filter((line) => line.type === 'error'));
const errorCount = computed(() => errorLines.value.length);
const typeLabels: Record<string, string> = {
  [StepType.Clone]: i18n.t('repo.pipeline.step_types.clone'),
  [StepType.Commands]: i18n.t('repo.pipeline.step_types.commands'),
  [StepType.Plugin]: i18n.t('repo.pipeline.step_types.plugin'),
  [StepType.Service]: i18n.t('repo.pipeline.step_types.service'),
  [StepType.Cache]: i18n.t('repo.pipeline.step_types.cache'),
};
const stepTypeLabel = computed(() => (step.value?.type ? (typeLabels[step.value.type] ?? '') : ''));

const collapsedCommands = ref(new Set<number>());

const commandMarker = '▶  ';

const groupedLogs = computed(() => {
  if (!log.value) return [];

  const blocks: LogBlock[] = [];
  let currentBlock: LogBlock | null = null;

  log.value.forEach((line) => {
    const trimmedText = (line.rawText || '').trim();
    const isCommand = trimmedText.startsWith(commandMarker) && trimmedText.slice(3).trim().length > 0;

    if (isCommand) {
      currentBlock = {
        command: line,
        lines: [],
        id: line.number,
        isActualCommand: true,
      };
      blocks.push(currentBlock);
    } else {
      if (!currentBlock) {
        currentBlock = {
          command: { number: 0, text: 'Initialization', type: null, index: -1 } as LogLine,
          lines: [],
          id: 0,
          isActualCommand: false,
        };
        blocks.push(currentBlock);
      }
      currentBlock.lines.push(line);
    }
  });

  return blocks;
});

const hasGroupedLogs = computed(() => {
  return groupedLogs.value.find((g) => g.isActualCommand);
});

// Stop a URL at a '<' so that if we are also converting ansi escapes at the end of a URL
// we don't include their closing </span> in the URL match.
const urlRegex = /https?:\/\/[^\s<]+/g;

function isScrolledToBottom(): boolean {
  if (!consoleElement.value) {
    return false;
  }
  // we use 5 as threshold
  return consoleElement.value.scrollHeight - consoleElement.value.scrollTop - consoleElement.value.clientHeight < 5;
}

function formatTime(time?: number): string {
  return time === undefined ? '' : `${time}s`;
}

function scrollToLine(number: number) {
  const group = groupedLogs.value.find(
    (entry) => entry.id === number || entry.lines.some((line) => line.number === number),
  );
  if (group && collapsedCommands.value.has(group.id)) {
    collapsedCommands.value.delete(group.id);
  }
  void nextTick(() => {
    document.getElementById(`L${number}`)?.scrollIntoView({
      block: 'center',
      behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth',
    });
  });
}

function nextMatch() {
  if (searchMatches.value.length === 0) {
    return;
  }
  matchIndex.value = (matchIndex.value + 1) % searchMatches.value.length;
  scrollToLine(searchMatches.value[matchIndex.value].number);
}

function jumpToFirstError() {
  const first = errorLines.value[0];
  if (first) {
    scrollToLine(first.number);
  }
}

function toggleGroup(id: number) {
  if (collapsedCommands.value.has(id)) {
    collapsedCommands.value.delete(id);
  } else {
    collapsedCommands.value.add(id);
  }
}

function expandAll() {
  collapsedCommands.value.clear();
}

function collapseAll() {
  const newSet = new Set<number>();
  groupedLogs.value.forEach((group) => {
    if (group.isActualCommand) {
      newSet.add(group.id);
    }
  });
  collapsedCommands.value = newSet;
}

function processText(text: string): string {
  let txt = ansiUp.value.ansi_to_html(`${decode(text)}\n`);
  txt = txt.replace(
    urlRegex,
    (url) => `<a href="${url}" target="_blank" rel="noopener noreferrer" class="underline">${url}</a>`,
  );
  return txt;
}

function writeLog(line: Partial<LogLine>) {
  const rawText = decode(line.text ?? '');
  const normalized = rawText.toLowerCase();
  const type: 'error' | 'warning' | null = /\b(?:error|failed|failure|fatal|panic)\b/.test(normalized)
    ? 'error'
    : /\bwarn(?:ing)?\b/.test(normalized)
      ? 'warning'
      : null;
  logBuffer.value.push({
    index: line.index ?? 0,
    number: (line.index ?? 0) + 1,
    text: processText(line.text ?? ''),
    rawText,
    time: line.time ?? 0,
    type,
  });
}

function scrollDown() {
  nextTick(() => {
    if (!consoleElement.value) {
      return;
    }
    consoleElement.value.scrollTop = consoleElement.value.scrollHeight;
  });
}

const flushLogs = debounce((scroll: boolean) => {
  const incoming = logBuffer.value;
  logBuffer.value = [];

  if (!log.value) {
    log.value = [];
  }

  if (incoming.length === 0) {
    return;
  }

  const existing = log.value;
  const seen = new Set(existing.map((line) => line.index));
  const fresh = incoming.filter((line) => !seen.has(line.index));

  if (fresh.length === 0) {
    return;
  }

  let lastTime = -1;
  for (let index = existing.length - 1; index >= 0; index -= 1) {
    const previous = existing[index];
    if (previous && previous.time !== undefined) {
      lastTime = previous.time;
      break;
    }
  }

  const normalized = fresh.map((line) => {
    const time = line.time === lastTime ? undefined : line.time;
    lastTime = line.time ?? lastTime;
    return time === line.time ? line : { ...line, time };
  });

  let next = [...existing, ...normalized];
  if (next.length > maxLineCount) {
    next = next.slice(-maxLineCount);
  }
  log.value = next;

  if (route.hash.length > 0) {
    nextTick(() => document.getElementById(route.hash.substring(1))?.scrollIntoView());
  } else if (scroll && autoScroll.value && isScrolledToBottom()) {
    scrollDown();
  }
}, 500);

async function fetchLogs(expectedSlug = stepSlug.value) {
  if (!repo?.value || !pipeline.value || !step.value) {
    return;
  }

  const logs = await apiClient.getLogs(repo.value.id, pipeline.value.number, step.value.id);
  if (expectedSlug !== stepSlug.value) {
    return;
  }

  logs?.forEach((line) => writeLog({ index: line.line, text: line.data, time: line.time }));
  flushLogs(false);
}

function openLogStream() {
  if (!repo?.value || !pipeline.value || !step.value) {
    return;
  }

  stream.value?.close();
  streamState.value = 'live';
  let opened = false;
  const events = apiClient.streamLogs(repo.value.id, pipeline.value.number, step.value.id, (line) => {
    writeLog({ index: line.line, text: line.data, time: line.time });
    flushLogs(true);
  });
  stream.value = events;

  events.addEventListener('open', () => {
    if (opened) {
      // EventSource reconnects on its own; pull anything missed while offline.
      void fetchLogs();
    }
    opened = true;
    streamState.value = 'live';
  });
  events.addEventListener('error', () => {
    streamState.value = 'reconnecting';
  });
}

async function loadLogs(force = false) {
  if (!force && loadedStepSlug.value === stepSlug.value) {
    return;
  }

  const slug = stepSlug.value;
  log.value = undefined;
  logBuffer.value = [];
  ansiUp.value = new AnsiUp();
  ansiUp.value.use_classes = true;
  stream.value?.close();
  stream.value = undefined;
  streamState.value = 'live';

  if (!hasLogs.value || !step.value) {
    return;
  }

  loadedStepSlug.value = slug;

  try {
    await fetchLogs(slug);
  } catch {
    if (slug === stepSlug.value) {
      log.value = [];
    }
  }

  if (slug !== stepSlug.value) {
    return;
  }

  if (isRunning.value) {
    openLogStream();
  }
}

async function deleteLogs() {
  if (!repo?.value || !pipeline.value || !step.value) {
    throw new Error('The repository, pipeline or step was undefined');
  }

  // TODO: use proper dialog (copy-pasted from web/src/components/secrets/SecretList.vue:deleteSecret)
  // eslint-disable-next-line no-alert
  if (!confirm(i18n.t('repo.pipeline.log_delete_confirm'))) {
    return;
  }

  try {
    await apiClient.deleteLogs(repo.value.id, pipeline.value.number, step.value.id);
    log.value = [];
  } catch (e) {
    notifications.notifyError(e as Error, i18n.t('repo.pipeline.log_delete_error'));
  }
}

// A stepless workflow has no `children`, so the deref is guarded.
function findStep(workflows: PipelineWorkflow[], pid: number): PipelineStep | undefined {
  return workflows.reduce(
    (prev, workflow) => {
      const result = (workflow.children ?? []).reduce(
        (prevChild, step) => {
          if (step.pid === pid) {
            return step;
          }

          return prevChild;
        },
        undefined as PipelineStep | undefined,
      );
      if (result) {
        return result;
      }

      return prev;
    },
    undefined as PipelineStep | undefined,
  );
}

onMounted(async () => {
  await loadLogs();
});

onBeforeUnmount(() => {
  stream.value?.close();
});

watch(searchQuery, () => {
  matchIndex.value = 0;
  const first = searchMatches.value[0];
  if (first) {
    scrollToLine(first.number);
  }
});

watch(stepSlug, async () => {
  await loadLogs();
});

watch(step, async (newStep, oldStep) => {
  if (oldStep?.name === newStep?.name) {
    if (oldStep?.finished !== newStep?.finished && autoScroll.value && isScrolledToBottom()) {
      scrollDown();
    }

    if (oldStep?.state !== newStep?.state) {
      await loadLogs(true);
    }
  }
});

const expandLogGroupWithPageHash = (hash: string) => {
  if (hash.startsWith('#L')) {
    const lineNum = Number.parseInt(hash.substring(2));
    const parentGroup = groupedLogs.value.find((g) => lineNum === g.id || g.lines.some((l) => l.number === lineNum));
    if (parentGroup && collapsedCommands.value.has(parentGroup.id)) {
      collapsedCommands.value.delete(parentGroup.id);
    }
  }
};

// When a user opens a step that has already finished running, collapse all log
// groups by default so they see only the command outline. This is opt-out via
// the "collapse log groups by default" user preference.
watch(loadedLogs, async (isLoaded, wasLoaded) => {
  // Only trigger when transitioning from unloaded to loaded state
  if (isLoaded && !wasLoaded && userConfig.value.collapseLogGroupsByDefault) {
    const isFinished = step.value && !['running', 'pending', 'started'].includes(step.value.state);
    if (isFinished) {
      // Wait for groupedLogs computed property to update
      await nextTick();
      collapseAll();
      expandLogGroupWithPageHash(route.hash);
    }
  }
});

// If route hash contain line that is in a collapsed log group, expand it
watch(
  () => route.hash,
  (newHash) => {
    expandLogGroupWithPageHash(newHash);
  },
  { immediate: true },
);
</script>

<style scoped>
.log-row {
  display: grid;
  grid-column: 1 / -1;
  grid-template-columns: min-content minmax(0, 1fr) min-content;
  content-visibility: auto;
  contain-intrinsic-size: auto 1.5rem;
}

@supports (grid-template-columns: subgrid) {
  .log-row {
    grid-template-columns: subgrid;
  }
}

.log-live-dot {
  animation: log-live 1.6s ease-in-out infinite;
}

@keyframes log-live {
  0%,
  100% {
    opacity: 0.45;
    transform: scale(0.85);
  }

  50% {
    opacity: 1;
    transform: scale(1);
  }
}

@media (prefers-reduced-motion: reduce) {
  .log-live-dot {
    animation: none;
  }
}
</style>
