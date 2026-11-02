<template>
  <button
    type="button"
    class="active-pipelines-toggle flex h-8 shrink-0 items-center gap-2 rounded-lg border px-2.5 text-xs font-medium transition-colors"
    :class="
      isOpen
        ? 'border-int-wp-primary-400/40 bg-int-wp-primary-400/10 text-int-wp-primary-400 dark:bg-int-wp-primary-400/15'
        : 'border-wp-background-400/60 bg-wp-background-100/60 text-wp-text-alt-100 hover:border-int-wp-primary-400/40 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 dark:border-white/10 dark:bg-white/5 dark:text-white/60 dark:hover:bg-white/10 dark:hover:text-white'
    "
    :title="pipelineCount > 0 ? `${$t('pipeline_feed')} (${pipelineCount})` : $t('pipeline_feed')"
    :aria-label="pipelineCount > 0 ? `${$t('pipeline_feed')} (${pipelineCount})` : $t('pipeline_feed')"
    :aria-expanded="isOpen"
    aria-controls="pipeline-feed-panel"
    @click="onToggle"
  >
    <Icon name="pulse" class="h-4 w-4 shrink-0" :class="{ 'text-int-wp-primary-400': pipelineCount > 0 }" />
    <span v-if="pipelineCount > 0" class="text-int-wp-primary-400 text-[11px] font-semibold tabular-nums">
      <!-- eslint-disable-next-line @intlify/vue-i18n/no-raw-text -->
      {{ pipelineCount > 9 ? '9+' : pipelineCount }}
    </span>
  </button>
</template>

<script lang="ts" setup>
import { useIntervalFn } from '@vueuse/core';
import { computed, onMounted, toRef } from 'vue';

import Icon from '~/components/atomic/Icon.vue';
import usePipelineFeed from '~/compositions/usePipelineFeed';

const pipelineFeed = usePipelineFeed();
const activePipelines = toRef(pipelineFeed, 'activePipelines');
const { isOpen, load, toggle } = pipelineFeed;
const pipelineCount = computed(() => activePipelines.value.length || 0);

async function refresh() {
  try {
    await load();
  } catch {
    // Keep the last feed visible if a background refresh fails.
  }
}

function onToggle() {
  toggle();
  if (isOpen.value) {
    void refresh();
  }
}

onMounted(() => {
  void refresh();
});

useIntervalFn(() => {
  if (document.visibilityState === 'visible') {
    void refresh();
  }
}, 10000);
</script>
