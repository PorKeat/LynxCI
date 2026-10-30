<template>
  <ListItem
    v-if="pipeline"
    class="group border-wp-background-400/70! bg-wp-background-200/60! hover:border-int-wp-primary-400/40! hover:bg-wp-control-neutral-100/70! dark:bg-wp-background-200/50! dark:hover:bg-wp-control-neutral-200/70! relative w-full overflow-hidden rounded-xl! p-0! backdrop-blur transition-colors hover:shadow-[0_16px_36px_-26px_rgba(246,96,8,0.45)] dark:border-white/10!"
  >
    <div class="flex w-full min-w-0 items-center gap-3 px-4 py-3">
      <span class="flex h-9 w-9 shrink-0 items-center justify-center rounded-full ring-1" :class="statusTone">
        <PipelineStatusIcon :status="pipeline.status" />
      </span>

      <div class="min-w-0 flex-1">
        <div class="flex min-w-0 items-center gap-2">
          <span class="text-wp-text-alt-100 shrink-0 text-xs font-medium tabular-nums">{{ pipelineNumberLabel }}</span>
          <template v-if="pipeline.event !== 'cron'">
            <img
              v-if="pipeline.author_avatar && !avatarFailed"
              class="ring-wp-background-400/60 hidden h-5 w-5 shrink-0 rounded-full object-cover ring-1 sm:block dark:ring-white/10"
              :src="pipeline.author_avatar"
              alt=""
              loading="lazy"
              @error="avatarFailed = true"
            />
            <img
              v-else
              :src="logoMark"
              class="hidden h-5 w-5 shrink-0 rounded-full object-cover sm:block"
              alt="LynxCI"
            />
          </template>
          <Icon v-else name="stopwatch" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
          <RenderMarkdown
            class="text-wp-text-100 min-w-0 truncate text-sm font-medium"
            :title="message"
            :content="shortMessage"
            inline
          />
        </div>

        <div class="text-wp-text-alt-100 mt-1 flex flex-wrap items-center gap-x-4 gap-y-1 text-xs">
          <span class="inline-flex min-w-0 items-center gap-1" :title="pipelineEventTitle">
            <Icon :name="eventIcon" class="h-3.5 w-3.5 shrink-0" />
            <span class="max-w-48 truncate">{{ prettyRef }}</span>
          </span>
          <span class="inline-flex items-center gap-1">
            <Icon name="commit" class="h-3.5 w-3.5" />
            <span>{{ pipeline.commit.slice(0, 10) }}</span>
          </span>
          <span
            class="inline-flex items-center gap-1"
            :title="
              durationElapsed > 0 ? $t('repo.pipeline.duration', { duration: durationAsNumber(durationElapsed) }) : ''
            "
          >
            <Icon name="duration" class="h-3.5 w-3.5" />
            <span>{{ duration }}</span>
          </span>
          <span class="inline-flex items-center gap-1" :title="$t('repo.pipeline.created', { created })">
            <Icon name="since" class="h-3.5 w-3.5" />
            <span>{{ since }}</span>
          </span>
        </div>
      </div>

      <Icon
        name="chevron-right"
        class="text-wp-text-alt-100 hidden h-5 w-5 shrink-0 transition-transform group-hover:translate-x-0.5 sm:block"
      />
    </div>

    <LynxWalk v-if="isRunning" />
  </ListItem>
</template>

<script lang="ts" setup>
import { computed, ref, toRef, watch } from 'vue';
import { useI18n } from 'vue-i18n';

import logoMark from '~/assets/logo-mark.png';
import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import ListItem from '~/components/atomic/ListItem.vue';
import RenderMarkdown from '~/components/atomic/RenderMarkdown.vue';
import { pipelineStatusColors } from '~/components/repo/pipeline/pipeline-status';
import LynxWalk from '~/components/repo/pipeline/LynxWalk.vue';
import PipelineStatusIcon from '~/components/repo/pipeline/PipelineStatusIcon.vue';
import { useDate } from '~/compositions/useDate';
import usePipeline from '~/compositions/usePipeline';
import type { Pipeline } from '~/lib/api/types';

const props = defineProps<{
  pipeline: Pipeline;
}>();

const { t } = useI18n();
const { durationAsNumber } = useDate();

const pipeline = toRef(props, 'pipeline');
const { since, duration, durationElapsed, message, shortMessage, prettyRef, created } = usePipeline(pipeline);
const isRunning = computed(() => pipeline.value.status === 'running' || pipeline.value.status === 'started');
const pipelineNumberLabel = computed(() => `#${pipeline.value.number}`);

const avatarFailed = ref(false);
watch(
  () => pipeline.value.author_avatar,
  () => {
    avatarFailed.value = false;
  },
);

const statusTone = computed(() => {
  switch (pipelineStatusColors[pipeline.value.status]) {
    case 'red':
      return 'bg-wp-error-100/10 ring-wp-error-100/20';
    case 'green':
      return 'bg-wp-state-ok-100/10 ring-wp-state-ok-100/20';
    case 'blue':
      return 'bg-wp-state-info-100/10 ring-wp-state-info-100/20';
    case 'orange':
      return 'bg-wp-state-warn-100/10 ring-wp-state-warn-100/20';
    default:
      return 'bg-wp-state-neutral-100/10 ring-wp-state-neutral-100/20';
  }
});

const eventIcon = computed<IconNames>(() => {
  switch (pipeline.value.event) {
    case 'pull_request':
      return 'pull-request';
    case 'pull_request_closed':
      return 'pull-request-closed';
    case 'pull_request_metadata':
      return 'pull-request-metadata';
    case 'deployment':
      return 'deployment';
    case 'tag':
    case 'release':
      return 'tag';
    case 'cron':
      return 'branch';
    case 'manual':
      return 'manual-pipeline';
    default:
      return 'branch';
  }
});

const pipelineEventTitle = computed(() => {
  switch (pipeline.value.event) {
    case 'pull_request':
      return t('repo.pipeline.event.pr');
    case 'pull_request_closed':
      return t('repo.pipeline.event.pr_closed');
    case 'pull_request_metadata':
      return t('repo.pipeline.event.pr_metadata');
    case 'deployment':
      return t('repo.pipeline.event.deploy');
    case 'tag':
      return t('repo.pipeline.event.tag');
    case 'release':
      return t('repo.pipeline.event.release');
    case 'cron':
      return t('repo.pipeline.event.cron');
    case 'manual':
      return t('repo.pipeline.event.manual');
    default:
      return t('repo.pipeline.event.push');
  }
});
</script>
