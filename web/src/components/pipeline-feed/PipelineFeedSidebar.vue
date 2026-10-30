<template>
  <aside
    v-if="isOpen"
    ref="target"
    class="border-wp-background-400/60 bg-wp-background-100/95 dark:bg-wp-background-300/95 z-50 flex flex-col overflow-y-auto border-l backdrop-blur-xl dark:border-white/10"
    :aria-label="$t('pipeline_feed')"
  >
    <div
      class="border-wp-background-400/50 sticky top-0 z-10 flex items-center gap-2 border-b bg-inherit px-4 py-3 dark:border-white/5"
    >
      <Icon name="agent" class="text-int-wp-primary-400 h-4 w-4" />
      <span class="text-wp-text-100 text-sm font-semibold tracking-tight">{{ $t('pipeline_feed') }}</span>
    </div>

    <div class="flex flex-col gap-1 p-2">
      <router-link
        v-for="pipeline in sortedPipelines"
        :key="pipeline.id"
        :to="{
          name: 'repo-pipeline',
          params: { repoId: pipeline.repo_id, pipelineId: pipeline.number },
        }"
        class="hover:bg-wp-control-neutral-100/70 rounded-xl px-2 py-2 transition-colors dark:hover:bg-white/5"
      >
        <PipelineFeedItem :pipeline="pipeline" />
      </router-link>

      <div
        v-if="sortedPipelines.length === 0"
        class="text-wp-text-alt-100 flex flex-col items-center gap-2 p-8 text-center text-sm"
      >
        <Icon name="agent" class="h-6 w-6" />
        {{ $t('repo.pipeline.no_pipelines') }}
      </div>
    </div>
  </aside>
</template>

<script lang="ts" setup>
import { onClickOutside } from '@vueuse/core';
import { ref } from 'vue';

import Icon from '~/components/atomic/Icon.vue';
import PipelineFeedItem from '~/components/pipeline-feed/PipelineFeedItem.vue';
import usePipelineFeed from '~/compositions/usePipelineFeed';

const pipelineFeed = usePipelineFeed();
const { close, isOpen, sortedPipelines } = pipelineFeed;

const target = ref<HTMLElement>();
onClickOutside(target, close, { ignore: ['.active-pipelines-toggle'] });
</script>
