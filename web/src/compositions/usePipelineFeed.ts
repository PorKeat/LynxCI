import { computed, ref, toRef } from 'vue';

import { usePipelineStore } from '~/store/pipelines';

import useAuthentication from './useAuthentication';

const feedOpen = ref(false);

function toggle() {
  feedOpen.value = !feedOpen.value;
}

function close() {
  feedOpen.value = false;
}

export default () => {
  const pipelineStore = usePipelineStore();
  const { isAuthenticated } = useAuthentication();

  const isOpen = computed(() => feedOpen.value && !!isAuthenticated);
  const sortedPipelines = toRef(pipelineStore, 'pipelineFeed');
  const activePipelines = toRef(pipelineStore, 'activePipelines');

  return {
    toggle,
    close,
    isOpen,
    sortedPipelines,
    activePipelines,
    load: pipelineStore.loadPipelineFeed,
  };
};
