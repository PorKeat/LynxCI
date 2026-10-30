<template>
  <Container full-width class="md:min-h-xs flex grow-0 flex-col gap-4 md:grow md:px-4">
    <div
      class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 flex flex-col gap-3 rounded-2xl border p-3 backdrop-blur sm:p-4 dark:border-white/10"
    >
      <div class="flex flex-wrap items-center gap-2">
        <span
          class="border-wp-background-400/70 bg-wp-background-100/70 dark:bg-wp-background-200/60 inline-flex items-center gap-2 rounded-full border px-2.5 py-1 text-xs font-medium dark:border-white/10"
        >
          <span class="h-1.5 w-1.5 rounded-full" :class="statusDotClass" />
          {{ statusLabel }}
        </span>
        <span class="text-wp-text-100 text-sm font-semibold">
          {{ $t('repo.pipeline.pipeline', { pipelineId: pipeline!.number }) }}
        </span>

        <div
          v-if="pipeline!.status !== 'blocked'"
          class="border-wp-background-400/70 bg-wp-background-100/60 dark:bg-wp-background-200/60 ml-auto flex w-full items-center gap-1 rounded-xl border p-1 sm:w-auto dark:border-white/10"
        >
          <button
            type="button"
            class="view-tab"
            :class="{ 'view-tab-active': viewMode === 'list' }"
            :aria-pressed="viewMode === 'list'"
            @click="viewMode = 'list'"
          >
            <Icon name="list" class="h-4 w-4" />
            <span>{{ $t('repo.pipeline.view_mode.list') }}</span>
          </button>
          <button
            type="button"
            class="view-tab"
            :class="{ 'view-tab-active': viewMode === 'flow' }"
            :aria-pressed="viewMode === 'flow'"
            @click="viewMode = 'flow'"
          >
            <Icon name="agent" class="h-4 w-4" />
            <span>{{ $t('repo.pipeline.view_mode.flow') }}</span>
          </button>
          <button
            type="button"
            class="view-tab"
            :class="{ 'view-tab-active': viewMode === 'timeline' }"
            :aria-pressed="viewMode === 'timeline'"
            @click="viewMode = 'timeline'"
          >
            <Icon name="timeline" class="h-4 w-4" />
            <span>{{ $t('repo.pipeline.view_mode.timeline') }}</span>
          </button>
        </div>
      </div>

      <div class="text-wp-text-alt-100 flex flex-wrap items-center gap-x-4 gap-y-2 text-xs">
        <span class="inline-flex min-w-0 items-center gap-1">
          <Icon name="branch" class="h-3.5 w-3.5 shrink-0" />
          <span class="text-wp-text-100 truncate font-medium">{{ prettyRef }}</span>
        </span>
        <a
          :href="pipeline!.forge_url"
          target="_blank"
          rel="noopener noreferrer"
          class="hover:text-wp-text-100 inline-flex items-center gap-1 transition-colors"
        >
          <Icon name="commit" class="h-3.5 w-3.5 shrink-0" />
          <span class="font-mono">{{ pipeline!.commit.slice(0, 10) }}</span>
        </a>
        <span class="inline-flex min-w-0 items-center gap-1.5">
          <img
            v-if="pipeline!.author_avatar && !avatarFailed"
            :src="pipeline!.author_avatar"
            alt=""
            class="ring-wp-background-400/60 h-5 w-5 shrink-0 rounded-full object-cover ring-1 dark:ring-white/10"
            loading="lazy"
            @error="avatarFailed = true"
          />
          <img v-else :src="logoMark" alt="LynxCI" class="h-5 w-5 shrink-0 rounded-full object-cover" />
          <span class="text-wp-text-100 truncate">{{ pipeline!.author }}</span>
        </span>
        <span
          :title="
            durationElapsed && durationElapsed > 0
              ? $t('repo.pipeline.duration', { duration: durationAsNumber(durationElapsed) })
              : ''
          "
          class="inline-flex items-center gap-1"
        >
          <Icon name="duration" class="h-3.5 w-3.5 shrink-0" />
          <span>{{ duration }}</span>
        </span>
        <span :title="$t('repo.pipeline.created', { created: created ?? '' })" class="inline-flex items-center gap-1">
          <Icon name="since" class="h-3.5 w-3.5 shrink-0" />
          <span>{{ since }}</span>
        </span>
      </div>
    </div>

    <div class="flex min-h-0 w-full grow flex-col gap-3 md:flex-row md:gap-0">
      <div class="flex min-h-0 min-w-0 flex-1 flex-col pb-2 md:pb-0">
        <PipelineStepList
          v-if="viewMode === 'list'"
          v-model:selected-step-id="selectedStepId"
          :class="{ 'hidden md:flex': pipeline!.status === 'blocked' }"
          :pipeline="pipeline!"
        />
        <PipelineGraph
          v-else-if="viewMode === 'flow'"
          v-model:selected-step-id="selectedStepId"
          :class="{ 'hidden md:flex': pipeline!.status === 'blocked' }"
          :pipeline="pipeline!"
        />
        <PipelineTimeline
          v-else
          v-model:selected-step-id="selectedStepId"
          :class="{ 'hidden md:flex': pipeline!.status === 'blocked' }"
          :pipeline="pipeline!"
        />
      </div>

      <div
        v-if="showLog"
        class="bg-wp-background-400/40 hover:bg-int-wp-primary-400/50 hidden w-1.5 shrink-0 cursor-col-resize rounded-full transition-colors md:block"
        :class="{ 'bg-int-wp-primary-400/60': resizing }"
        @pointerdown="startResize"
      />

      <div
        v-if="rightPaneVisible"
        class="relative flex min-h-0 w-full shrink-0 basis-full flex-col md:w-(--log-width) md:max-w-[900px] md:min-w-[360px] md:basis-auto"
        :style="{ '--log-width': `${logWidth}px` }"
      >
        <div v-if="showErrorPanel" class="mb-4 w-full md:mb-auto">
          <Panel>
            <div class="flex flex-col items-center gap-4 text-center">
              <Icon name="status-error" class="text-wp-error-100 h-16 w-16" size="1.5rem" />
              <span class="text-xl">{{ $t('repo.pipeline.we_got_some_errors') }}</span>
              <Button color="red" :text="$t('repo.pipeline.show_errors')" :to="{ name: 'repo-pipeline-errors' }" />
            </div>
          </Panel>
        </div>

        <div v-else-if="pipeline!.status === 'blocked'" class="mb-4 w-full md:mb-auto">
          <Panel>
            <div class="flex flex-col items-center gap-4">
              <Icon name="status-blocked" size="1.5rem" class="h-16 w-16" />
              <span class="text-xl">{{ $t('repo.pipeline.protected.awaits') }}</span>
              <div v-if="repoPermissions!.push" class="flex flex-wrap items-center justify-center gap-2">
                <Button
                  color="primary"
                  :text="$t('repo.pipeline.protected.approve')"
                  :is-loading="isApprovingPipeline"
                  @click="approvePipeline"
                />
                <Button
                  color="red"
                  :text="$t('repo.pipeline.protected.decline')"
                  :is-loading="isDecliningPipeline"
                  @click="declinePipeline"
                />
              </div>
            </div>
          </Panel>
        </div>

        <div v-else-if="pipeline!.status === 'declined'" class="mb-4 w-full md:mb-auto">
          <Panel>
            <div class="flex flex-col items-center gap-4">
              <Icon name="status-declined" size="1.5rem" class="text-wp-error-100 h-16 w-16" />
              <p class="text-xl">{{ $t('repo.pipeline.protected.declined') }}</p>
            </div>
          </Panel>
        </div>

        <PipelineLog v-else-if="selectedStepId !== null" v-model:step-id="selectedStepId" :pipeline="pipeline!" />
      </div>
    </div>
  </Container>
</template>

<script lang="ts" setup>
import { useStorage } from '@vueuse/core';
import { computed, onBeforeUnmount, ref, toRef, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute, useRouter } from 'vue-router';

import logoMark from '~/assets/logo-mark.png';
import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import Container from '~/components/layout/Container.vue';
import Panel from '~/components/layout/Panel.vue';
import PipelineGraph from '~/components/repo/pipeline/PipelineGraph.vue';
import { pipelineStatusColors } from '~/components/repo/pipeline/pipeline-status';
import PipelineLog from '~/components/repo/pipeline/PipelineLog.vue';
import PipelineStepList from '~/components/repo/pipeline/PipelineStepList.vue';
import PipelineTimeline from '~/components/repo/pipeline/PipelineTimeline.vue';
import useApiClient from '~/compositions/useApiClient';
import { useAsyncAction } from '~/compositions/useAsyncAction';
import { useDate } from '~/compositions/useDate';
import { requiredInject } from '~/compositions/useInjectProvide';
import useNotifications from '~/compositions/useNotifications';
import usePipeline from '~/compositions/usePipeline';
import { useWPTitle } from '~/compositions/useWPTitle';
import type { PipelineStatus, PipelineStep } from '~/lib/api/types';
import { anyStepStarted, pipelineHasErrorsToShow, pipelineHasNonWarningErrors } from '~/lib/pipeline';

const props = defineProps<{
  stepId?: string | null;
}>();

const apiClient = useApiClient();
const router = useRouter();
const route = useRoute();
const notifications = useNotifications();
const i18n = useI18n();

const pipeline = requiredInject('pipeline');
const repo = requiredInject('repo');
const repoPermissions = requiredInject('repo-permissions');

const stepId = toRef(props, 'stepId');

const defaultStepId = computed(() => pipeline.value?.workflows?.[0]?.children?.[0]?.pid ?? null);

// Replace the log view with the error panel for parse errors, or for workflow
// runtime errors when no step produced logs yet. If steps already ran (e.g.
// the error happened during cleanup), keep the logs accessible; the errors
// tab still points to the details.
const showErrorPanel = computed(() =>
  anyStepStarted(pipeline.value)
    ? pipelineHasNonWarningErrors(pipeline.value)
    : pipelineHasErrorsToShow(pipeline.value),
);

const selectedStepId = computed({
  get() {
    if (stepId.value !== '' && stepId.value !== null && stepId.value !== undefined) {
      const id = Number.parseInt(stepId.value, 10);

      let step = pipeline.value.workflows?.find((workflow) => workflow.pid === id)?.children?.[0];
      if (step) {
        return step.pid;
      }

      step = pipeline.value?.workflows?.reduce(
        (prev, p) => prev || p.children?.find((c) => c.pid === id),
        undefined as PipelineStep | undefined,
      );
      if (step) {
        return step.pid;
      }

      // return fallback if step-id is provided, but step cannot be found
      return defaultStepId.value;
    }

    // is opened on >= md-screen
    if (window.innerWidth > 768) {
      return defaultStepId.value;
    }

    return null;
  },
  set(_selectedStepId: number | null) {
    if (_selectedStepId === null) {
      router.replace({ params: { ...route.params, stepId: '' } });
      return;
    }

    router.replace({ params: { ...route.params, stepId: `${_selectedStepId}` } });
  },
});

type ViewMode = 'list' | 'flow' | 'timeline';
const storedViewMode = useStorage<string>('lynx-ci:pipeline-view', 'list');
const viewMode = computed<ViewMode>({
  get: () => {
    if (storedViewMode.value === 'graph') {
      return 'flow';
    }
    if (storedViewMode.value === 'flow' || storedViewMode.value === 'timeline') {
      return storedViewMode.value;
    }
    return 'list';
  },
  set: (value) => {
    storedViewMode.value = value;
  },
});
const logWidth = useStorage('lynx-ci:log-width', 520);
const resizing = ref(false);
let stopResize: (() => void) | undefined;
const showLog = computed(
  () =>
    selectedStepId.value !== null &&
    !showErrorPanel.value &&
    pipeline.value.status !== 'blocked' &&
    pipeline.value.status !== 'declined',
);
const rightPaneVisible = computed(
  () =>
    showLog.value ||
    showErrorPanel.value ||
    pipeline.value.status === 'blocked' ||
    pipeline.value.status === 'declined',
);

function startResize(event: PointerEvent) {
  event.preventDefault();
  resizing.value = true;
  const startX = event.clientX;
  const startWidth = logWidth.value;

  const onMove = (moveEvent: PointerEvent) => {
    logWidth.value = Math.min(900, Math.max(360, startWidth + (startX - moveEvent.clientX)));
  };

  const stop = () => {
    resizing.value = false;
    window.removeEventListener('pointermove', onMove);
    window.removeEventListener('pointerup', stop);
    document.body.style.cursor = '';
    document.body.style.userSelect = '';
    stopResize = undefined;
  };

  document.body.style.cursor = 'col-resize';
  document.body.style.userSelect = 'none';
  window.addEventListener('pointermove', onMove);
  window.addEventListener('pointerup', stop, { once: true });
  stopResize = stop;
}

onBeforeUnmount(() => stopResize?.());
const avatarFailed = ref(false);
watch(
  () => pipeline.value?.author_avatar,
  () => {
    avatarFailed.value = false;
  },
);

const { prettyRef, duration, since, created, durationElapsed } = usePipeline(pipeline);
const { durationAsNumber } = useDate();

const statusLabels: Record<PipelineStatus, string> = {
  blocked: i18n.t('repo.pipeline.status.blocked'),
  declined: i18n.t('repo.pipeline.status.declined'),
  error: i18n.t('repo.pipeline.status.error'),
  failure: i18n.t('repo.pipeline.status.failure'),
  killed: i18n.t('repo.pipeline.status.killed'),
  pending: i18n.t('repo.pipeline.status.pending'),
  running: i18n.t('repo.pipeline.status.running'),
  skipped: i18n.t('repo.pipeline.status.skipped'),
  canceled: i18n.t('repo.pipeline.status.canceled'),
  started: i18n.t('repo.pipeline.status.started'),
  success: i18n.t('repo.pipeline.status.success'),
};
const statusLabel = computed(() => statusLabels[pipeline.value.status]);
const statusDotClass = computed(() => {
  switch (pipelineStatusColors[pipeline.value.status]) {
    case 'red':
      return 'bg-wp-error-100';
    case 'green':
      return 'bg-wp-state-ok-100';
    case 'blue':
      return 'bg-wp-state-info-100';
    case 'orange':
      return 'bg-wp-state-warn-100';
    default:
      return 'bg-wp-state-neutral-100';
  }
});

const { doSubmit: approvePipeline, isLoading: isApprovingPipeline } = useAsyncAction(async () => {
  await apiClient.approvePipeline(repo.value.id, `${pipeline.value.number}`);
  notifications.notify({ title: i18n.t('repo.pipeline.protected.approve_success'), type: 'success' });
});

const { doSubmit: declinePipeline, isLoading: isDecliningPipeline } = useAsyncAction(async () => {
  await apiClient.declinePipeline(repo.value.id, `${pipeline.value.number}`);
  notifications.notify({ title: i18n.t('repo.pipeline.protected.decline_success'), type: 'success' });
});

useWPTitle(
  computed(() => [
    i18n.t('repo.pipeline.tasks'),
    i18n.t('repo.pipeline.pipeline', { pipelineId: pipeline.value.number }),
    repo.value.full_name,
  ]),
);
</script>

<style scoped>
@reference '~/tailwind.css';

.view-tab {
  @apply text-wp-text-alt-100 hover:text-wp-text-100 inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg px-2.5 py-1.5 text-xs font-medium transition-colors sm:flex-none;
}

.view-tab-active {
  @apply bg-int-wp-primary-400 text-white shadow-[0_6px_18px_-10px_rgba(246,96,8,0.9)] hover:text-white;
}
</style>
