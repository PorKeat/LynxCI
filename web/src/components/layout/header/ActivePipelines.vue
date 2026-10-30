<template>
  <IconButton
    v-if="pipelineCount > 0"
    :title="`${$t('pipeline_feed')} (${pipelineCount})`"
    class="active-pipelines-toggle relative"
    @click="toggle"
  >
    <span
      class="bg-int-wp-primary-400/15 text-int-wp-primary-400 ring-int-wp-primary-400/25 flex h-7 min-w-7 items-center justify-center rounded-lg px-1.5 text-xs font-semibold ring-1"
    >
      <!-- eslint-disable-next-line @intlify/vue-i18n/no-raw-text -->
      {{ pipelineCount > 9 ? '9+' : pipelineCount }}
    </span>
  </IconButton>
</template>

<script lang="ts" setup>
import { computed, onMounted, toRef } from 'vue';

import IconButton from '~/components/atomic/IconButton.vue';
import usePipelineFeed from '~/compositions/usePipelineFeed';

const pipelineFeed = usePipelineFeed();
const activePipelines = toRef(pipelineFeed, 'activePipelines');
const { toggle } = pipelineFeed;
const pipelineCount = computed(() => activePipelines.value.length || 0);

onMounted(async () => {
  await pipelineFeed.load();
});
</script>
