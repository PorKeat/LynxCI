<template>
  <div class="mb-4 flex flex-wrap items-center gap-2">
    <span
      class="bg-wp-background-100/70 text-wp-text-alt-100 ring-wp-background-400/60 dark:bg-wp-background-200/50 inline-flex items-center gap-2 rounded-full px-3 py-1 text-xs font-medium ring-1 dark:ring-white/10"
    >
      <Icon name="branch" class="h-3.5 w-3.5" />
      {{ $t('repo.pipeline.pipelines_for', { branch }) }}
    </span>
  </div>
  <PipelineList :pipelines="pipelines" :repo="repo" />
</template>

<script lang="ts" setup>
import { computed, toRef } from 'vue';
import { useI18n } from 'vue-i18n';

import Icon from '~/components/atomic/Icon.vue';
import PipelineList from '~/components/repo/pipeline/PipelineList.vue';
import { requiredInject } from '~/compositions/useInjectProvide';
import { useWPTitle } from '~/compositions/useWPTitle';

const props = defineProps<{
  branch: string;
}>();

const branch = toRef(props, 'branch');
const repo = requiredInject('repo');

const allPipelines = requiredInject('pipelines');
const pipelines = computed(() =>
  allPipelines.value.filter(
    (b) =>
      b.branch === branch.value &&
      b.event !== 'pull_request' &&
      b.event !== 'pull_request_closed' &&
      b.event !== 'pull_request_metadata',
  ),
);

const { t } = useI18n();
useWPTitle(computed(() => [t('repo.activity'), branch.value, repo.value.full_name]));
</script>
