<template>
  <div v-for="option in options" :key="option.value" class="mb-3 flex items-start gap-3">
    <input
      :id="`radio-${id}-${option.value}`"
      type="radio"
      class="radio border-wp-control-neutral-300/80 bg-wp-background-100/70 checked:border-int-wp-primary-400 checked:bg-int-wp-primary-400 focus-visible:ring-int-wp-primary-400/30 relative mt-0.5 h-[18px] w-[18px] shrink-0 cursor-pointer appearance-none rounded-full border transition-colors focus-visible:ring-2 focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50 dark:border-white/20 dark:bg-white/5"
      :value="option.value"
      :checked="innerValue?.includes(option.value)"
      :disabled="disabled || false"
      @click="innerValue = option.value"
    />
    <div class="flex min-w-0 flex-col">
      <label class="text-wp-text-100 cursor-pointer text-sm font-medium" :for="`radio-${id}-${option.value}`">{{
        option.text
      }}</label>
      <span v-if="option.description" class="text-wp-text-alt-100 text-xs leading-relaxed">{{
        option.description
      }}</span>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed, toRef } from 'vue';

import type { RadioOption } from './form.types';

const props = defineProps<{
  modelValue: string;
  options: RadioOption[];
  disabled?: boolean;
}>();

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

const id = (Math.random() + 1).toString(36).substring(7);
</script>

<style scoped>
@reference '~/tailwind.css';

.radio {
  width: 1.125rem;
  height: 1.125rem;
  appearance: none;
  outline: 0;
  cursor: pointer;
  transition: background 175ms cubic-bezier(0.1, 0.1, 0.25, 1);
}

.radio::before {
  position: absolute;
  content: '';
  display: block;
  top: 50%;
  left: 50%;
  width: 0.4rem;
  height: 0.4rem;
  border-radius: 50%;
  background: white;
  transform: translate(-50%, -50%);
  opacity: 0;
}

.radio:disabled::before {
  border-color: var(--wp-text-alt-100);
}

.radio:checked::before {
  opacity: 1;
}
</style>
