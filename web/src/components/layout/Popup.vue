<template>
  <!-- overlay -->
  <div v-if="open" class="fixed inset-0 z-40 bg-black/60 backdrop-blur-sm print:hidden" @click="$emit('close')" />
  <!-- overlay end -->
  <div v-if="open" class="fixed inset-0 z-50 flex items-center justify-center p-4 print:hidden">
    <div role="dialog" aria-modal="true" class="max-h-[calc(100vh-2rem)] w-full max-w-2xl overflow-y-auto">
      <slot />
    </div>
  </div>
</template>

<script lang="ts" setup>
import { onKeyStroke } from '@vueuse/core';
import { toRef } from 'vue';

const props = defineProps<{
  open: boolean;
}>();

const emit = defineEmits<{
  (event: 'close'): void;
}>();

const open = toRef(props, 'open');

onKeyStroke('Escape', (e) => {
  e.preventDefault();
  if (open.value) {
    emit('close');
  }
});
</script>
