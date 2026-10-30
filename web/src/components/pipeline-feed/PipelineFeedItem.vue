<template>
  <div v-if="pipeline" class="text-wp-text-100 flex w-full items-start gap-3">
    <span
      class="border-wp-background-400/50 bg-wp-background-100/70 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
    >
      <PipelineStatusIcon :status="pipeline.status" class="[&_svg]:h-4 [&_svg]:w-4" />
    </span>

    <div class="min-w-0 flex-1">
      <router-link
        :to="{
          name: 'repo',
          params: { repoId: pipeline.repo_id },
        }"
        class="text-wp-text-100 hover:text-int-wp-primary-400 block truncate text-sm font-medium transition-colors"
      >
        <!-- eslint-disable-next-line @intlify/vue-i18n/no-raw-text -->
        {{ repo?.owner }} / {{ repo?.name }}
      </router-link>
      <RenderMarkdown
        class="text-wp-text-alt-100 mt-0.5 overflow-hidden text-xs text-ellipsis whitespace-nowrap"
        :title="message"
        :content="shortMessage"
        inline
      />
      <div class="text-wp-text-alt-100 mt-1.5 flex flex-wrap items-center gap-3 text-[11px]">
        <span class="flex items-center gap-1" :title="created">
          <Icon name="since" class="h-3.5 w-3.5" />
          {{ since }}
        </span>
        <span class="flex items-center gap-1">
          <Icon name="duration" class="h-3.5 w-3.5" />
          {{ duration }}
        </span>
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed, toRef } from 'vue';

import Icon from '~/components/atomic/Icon.vue';
import RenderMarkdown from '~/components/atomic/RenderMarkdown.vue';
import PipelineStatusIcon from '~/components/repo/pipeline/PipelineStatusIcon.vue';
import usePipeline from '~/compositions/usePipeline';
import type { PipelineFeed } from '~/lib/api/types';
import { useRepoStore } from '~/store/repos';

const props = defineProps<{
  pipeline: PipelineFeed;
}>();

const repoStore = useRepoStore();

const pipeline = toRef(props, 'pipeline');
const repo = repoStore.getRepo(computed(() => pipeline.value.repo_id));

const { since, duration, shortMessage, message, created } = usePipeline(pipeline);
</script>
