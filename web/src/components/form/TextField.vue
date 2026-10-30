<template>
  <input
    v-if="lines === 1"
    v-model="innerValue"
    class="border-wp-control-neutral-300/70 bg-wp-background-100/70 text-wp-text-100 placeholder:text-wp-text-alt-100 focus-visible:border-int-wp-primary-400/70 focus-visible:ring-int-wp-primary-400/20 h-9 w-full rounded-lg border px-3 text-sm transition-colors focus-visible:ring-2 focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50 dark:border-white/10 dark:bg-white/5"
    :disabled="disabled"
    :type="type"
    :placeholder="placeholder"
  />
  <textarea
    v-else
    v-model="innerValue"
    class="border-wp-control-neutral-300/70 bg-wp-background-100/70 text-wp-text-100 placeholder:text-wp-text-alt-100 focus-visible:border-int-wp-primary-400/70 focus-visible:ring-int-wp-primary-400/20 min-h-24 w-full rounded-lg border px-3 py-2 text-sm transition-colors focus-visible:ring-2 focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50 dark:border-white/10 dark:bg-white/5"
    :disabled="disabled"
    :placeholder="placeholder"
    :rows="lines"
  />
</template>

<script lang="ts" setup>
import { computed, toRef } from 'vue';

const props = withDefaults(
  defineProps<{
    modelValue?: string;
    placeholder?: string;
    type?: string;
    lines?: number;
    disabled?: boolean;
  }>(),
  {
    modelValue: '',
    placeholder: '',
    type: 'text',
    lines: 1,
  },
);

const emit = defineEmits<{
  (event: 'update:modelValue', value: string): void;
}>();

const modelValue = toRef(props, 'modelValue');
const innerValue = computed({
  get: () => modelValue.value,
  set: (value) => {
    emit('update:modelValue', value);
  },
});
</script>
