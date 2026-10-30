<template>
  <div class="relative">
    <select
      v-bind="$attrs"
      v-model="innerValue"
      class="border-wp-control-neutral-300/70 bg-wp-background-100/70 text-wp-text-100 focus-visible:border-int-wp-primary-400/70 focus-visible:ring-int-wp-primary-400/20 h-9 w-full appearance-none rounded-lg border px-3 pr-9 text-sm transition-colors focus-visible:ring-2 focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50 dark:border-white/10 dark:bg-white/5"
    >
      <option v-if="placeholder" value="" class="hidden">{{ placeholder }}</option>
      <option v-for="option in options" :key="option.value" :value="option.value" class="text-wp-text-100">
        {{ option.text }}
      </option>
    </select>
    <Icon
      name="chevron-right"
      class="text-wp-text-alt-100 pointer-events-none absolute top-1/2 right-3 h-4 w-4 -translate-y-1/2 rotate-90"
    />
  </div>
</template>

<script lang="ts" setup>
import { computed, toRef } from 'vue';

import Icon from '~/components/atomic/Icon.vue';

import type { SelectOption } from './form.types';

defineOptions({ inheritAttrs: false });

const props = defineProps<{
  modelValue: string;
  placeholder?: string;
  options: SelectOption[];
}>();

const emit = defineEmits<{
  (event: 'update:modelValue', value: string): void;
}>();

const modelValue = toRef(props, 'modelValue');
const innerValue = computed({
  get: () => modelValue.value,
  set: (selectedValue) => {
    emit('update:modelValue', selectedValue);
  },
});
</script>
