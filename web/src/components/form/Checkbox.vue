<template>
  <div class="mb-3 flex items-start gap-3">
    <input
      :id="`checkbox-${id}`"
      type="checkbox"
      class="checkbox border-wp-control-neutral-300/80 bg-wp-background-100/70 checked:border-int-wp-primary-400 checked:bg-int-wp-primary-400 focus-visible:ring-int-wp-primary-400/30 relative mt-0.5 h-[18px] w-[18px] shrink-0 cursor-pointer appearance-none rounded-md border transition-colors focus-visible:ring-2 focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50 dark:border-white/20 dark:bg-white/5"
      :checked="innerValue"
      :disabled="disabled || false"
      @click="innerValue = !innerValue"
    />
    <div class="flex min-w-0 flex-col">
      <label class="text-wp-text-100 cursor-pointer text-sm font-medium" :for="`checkbox-${id}`">{{ label }}</label>
      <span v-if="description" class="text-wp-text-alt-100 text-xs leading-relaxed">{{ description }}</span>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed, toRef } from 'vue';

const props = defineProps<{
  modelValue: boolean;
  label: string;
  description?: string;
  disabled?: boolean;
}>();

const emit = defineEmits<{
  (event: 'update:modelValue', value: boolean): void;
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

.checkbox {
  width: 1.125rem;
  height: 1.125rem;
  appearance: none;
  outline: 0;
  cursor: pointer;
  transition: background 175ms cubic-bezier(0.1, 0.1, 0.25, 1);
}

.checkbox::before {
  position: absolute;
  content: '';
  display: block;
  top: 50%;
  left: 50%;
  width: 0.35rem;
  height: 0.7rem;
  border-style: solid;
  border-color: white;
  border-width: 0 2px 2px 0;
  transform: translate(-50%, -60%) rotate(45deg);
  opacity: 0;
}

.checkbox:disabled::before {
  border-color: var(--wp-text-alt-100);
}

.checkbox:checked::before {
  opacity: 1;
}
</style>
