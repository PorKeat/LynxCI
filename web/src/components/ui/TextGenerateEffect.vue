<!--
  Adapted from Inspira UI's Text Generate Effect (MIT).
  Source: https://inspira-ui.com/docs/en/components/text-animations/text-generate-effect
  Adds reduced-motion support, a span root for headings, and re-render-safe state.
-->
<template>
  <span :class="cn('block leading-snug tracking-wide', props.class)">
    <span>
      <span v-for="(word, idx) in wordsArray" :key="word + idx" class="inline-block" :style="spanStyle(idx)">
        {{ word }}&nbsp;
      </span>
    </span>
  </span>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';

import { cn } from '~/lib/utils';

const props = withDefaults(
  defineProps<{
    words: string;
    filter?: boolean;
    duration?: number;
    delay?: number;
    class?: string;
  }>(),
  {
    duration: 0.7,
    delay: 0,
    filter: true,
    class: '',
  },
);

const wordsArray = computed(() => props.words.split(' '));
const revealed = ref<boolean[]>([]);

function spanStyle(idx: number) {
  const on = revealed.value[idx] === true;
  return {
    opacity: on ? 1 : 0,
    filter: on ? 'none' : props.filter ? 'blur(10px)' : 'none',
    transition: `opacity ${props.duration}s, filter ${props.duration}s`,
  };
}

onMounted(() => {
  revealed.value = wordsArray.value.map(() => false);

  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    revealed.value = wordsArray.value.map(() => true);
    return;
  }

  window.setTimeout(() => {
    wordsArray.value.forEach((_, idx) => {
      window.setTimeout(() => {
        revealed.value[idx] = true;
      }, idx * 200);
    });
  }, props.delay);
});
</script>
