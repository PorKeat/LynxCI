<template>
  <a
    :href="`${docsUrl}`"
    :title="$t('documentation_for', { topic })"
    target="_blank"
    class="text-wp-text-alt-100 hover:text-int-wp-primary-400 cursor-pointer transition-colors"
  >
    <Icon name="question" class="h-4! w-4!" />
  </a>
</template>

<script lang="ts" setup>
import { computed, toRef } from 'vue';

import Icon from '~/components/atomic/Icon.vue';

const props = defineProps<{
  url: string;
  topic: string;
}>();

const url = toRef(props, 'url');
const topic = toRef(props, 'topic');
const docsUrl = computed(() => (url.value.startsWith('http') ? url.value : `https://lynx-ci.org/${url.value}`));
</script>
