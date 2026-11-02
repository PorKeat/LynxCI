<template>
  <div class="relative">
    <button
      v-bind="$attrs"
      ref="triggerRef"
      type="button"
      role="combobox"
      aria-haspopup="listbox"
      :aria-expanded="isOpen"
      :aria-controls="panelId"
      :aria-required="isRequired ? 'true' : undefined"
      class="border-wp-control-neutral-300/70 bg-wp-background-100/70 text-wp-text-100 focus-visible:border-int-wp-primary-400/70 focus-visible:ring-int-wp-primary-400/20 flex h-9 w-full items-center justify-between gap-2 rounded-lg border px-3 text-left text-sm transition-colors focus-visible:ring-2 focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50 dark:border-white/10 dark:bg-white/5"
      :class="{
        'border-int-wp-primary-400/60 ring-int-wp-primary-400/15 ring-2': isOpen,
        'text-wp-text-alt-100': !selectedOption,
      }"
      @click="toggle"
      @keydown="onTriggerKeydown"
    >
      <span class="min-w-0 flex-1 truncate">{{ selectedOption?.text ?? placeholder ?? '' }}</span>
      <Icon
        name="chevron-down"
        class="text-wp-text-alt-100 h-4 w-4 shrink-0 transition-transform"
        :class="{ 'rotate-180': isOpen }"
      />
    </button>

    <Teleport to="body">
      <div
        v-if="isOpen"
        :id="panelId"
        ref="panelRef"
        role="listbox"
        :aria-label="placeholder"
        class="border-wp-background-400/70 bg-wp-background-100/95 dark:bg-wp-background-300/95 fixed z-[70] flex flex-col overflow-hidden rounded-xl border shadow-2xl backdrop-blur-xl dark:border-white/10"
        :style="panelStyle"
        @keydown.esc.stop.prevent="close()"
      >
        <div v-if="showSearch" class="border-wp-background-400/50 border-b p-2 dark:border-white/5">
          <div
            class="border-wp-background-400/60 bg-wp-background-100/70 dark:bg-wp-background-200/50 flex items-center gap-2 rounded-lg border px-2.5 py-1.5 dark:border-white/10"
          >
            <Icon name="search" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
            <input
              ref="searchInput"
              v-model="query"
              type="text"
              class="text-wp-text-100 placeholder:text-wp-text-alt-100 min-w-0 flex-1 bg-transparent text-xs outline-none"
              :placeholder="$t('search')"
              :aria-label="$t('search')"
              @input="activeIndex = 0"
              @keydown="onSearchKeydown"
            />
          </div>
        </div>

        <div class="min-h-0 flex-1 overflow-y-auto p-1.5">
          <button
            v-for="(option, index) in filteredOptions"
            :key="option.value"
            type="button"
            role="option"
            :data-value="option.value"
            :aria-selected="option.value === modelValue"
            class="focus-visible:ring-int-wp-primary-400/30 flex w-full items-center gap-2 rounded-lg px-2.5 py-2 text-left text-sm transition-colors focus-visible:ring-2 focus-visible:outline-none"
            :class="[
              option.value === modelValue
                ? 'bg-int-wp-primary-400/10 text-wp-text-100'
                : 'text-wp-text-100 hover:bg-wp-control-neutral-100/70 dark:hover:bg-white/5',
              index === activeIndex ? 'ring-int-wp-primary-400/20 ring-1' : '',
            ]"
            @click="selectOption(option)"
            @focus="activeIndex = index"
            @keydown="onOptionKeydown($event, index)"
          >
            <span class="min-w-0 flex-1">
              <span class="block truncate">{{ option.text }}</span>
              <span v-if="option.description" class="text-wp-text-alt-100 mt-0.5 block truncate text-[11px]">
                {{ option.description }}
              </span>
            </span>
            <Icon
              v-if="option.value === modelValue"
              name="status-success"
              class="text-int-wp-primary-400 h-4 w-4 shrink-0"
            />
          </button>

          <div v-if="filteredOptions.length === 0" class="text-wp-text-alt-100 px-3 py-6 text-center text-xs">
            {{ $t('empty_list') }}
          </div>
        </div>
      </div>
    </Teleport>
  </div>
</template>

<script lang="ts" setup>
import { computed, nextTick, onBeforeUnmount, onMounted, ref, useAttrs } from 'vue';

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

let selectSequence = 0;
const panelId = `lynx-select-${++selectSequence}`;
const attrs = useAttrs();

const triggerRef = ref<HTMLButtonElement>();
const panelRef = ref<HTMLElement>();
const searchInput = ref<HTMLInputElement>();
const isOpen = ref(false);
const query = ref('');
const activeIndex = ref(0);
const position = ref({ top: 0, left: 0, width: 0, maxHeight: 320 });

const selectedOption = computed(() => props.options.find((option) => option.value === props.modelValue));
const selectedIndex = computed(() => {
  const index = props.options.findIndex((option) => option.value === props.modelValue);
  return index < 0 ? 0 : index;
});
const filteredOptions = computed(() => {
  const search = query.value.trim().toLowerCase();
  if (!search) {
    return props.options;
  }
  return props.options.filter((option) => option.text.toLowerCase().includes(search));
});
const showSearch = computed(() => props.options.length > 7);
const isRequired = computed(() => attrs.required !== undefined && attrs.required !== false);
const panelStyle = computed(() => ({
  top: `${position.value.top}px`,
  left: `${position.value.left}px`,
  width: `${position.value.width}px`,
  maxHeight: `${position.value.maxHeight}px`,
}));

function updatePosition() {
  const rect = triggerRef.value?.getBoundingClientRect();
  if (!rect) {
    return;
  }

  const margin = 8;
  const width = Math.min(Math.max(rect.width, 220), window.innerWidth - margin * 2);
  const left = Math.min(Math.max(margin, rect.left), window.innerWidth - width - margin);
  const spaceBelow = window.innerHeight - rect.bottom - margin;
  const spaceAbove = rect.top - margin;
  const openAbove = spaceBelow < 220 && spaceAbove > spaceBelow;
  const maxHeight = Math.min(320, Math.max(180, openAbove ? spaceAbove : spaceBelow));
  const top = openAbove ? Math.max(margin, rect.top - maxHeight - margin) : rect.bottom + margin;

  position.value = { top, left, width, maxHeight };
}

function focusOption(index: number) {
  if (filteredOptions.value.length === 0) {
    return;
  }
  const nextIndex = Math.min(Math.max(0, index), filteredOptions.value.length - 1);
  activeIndex.value = nextIndex;
  nextTick(() => {
    const options = panelRef.value?.querySelectorAll<HTMLElement>('[role="option"]');
    const option = options?.[nextIndex];
    option?.focus();
    option?.scrollIntoView?.({ block: 'nearest' });
  });
}

async function openSelect() {
  updatePosition();
  query.value = '';
  activeIndex.value = selectedIndex.value;
  isOpen.value = true;
  await nextTick();
  updatePosition();
  if (showSearch.value) {
    searchInput.value?.focus();
  } else {
    focusOption(selectedIndex.value);
  }
}

function close(restoreFocus = true) {
  isOpen.value = false;
  query.value = '';
  activeIndex.value = 0;
  if (restoreFocus) {
    nextTick(() => triggerRef.value?.focus());
  }
}

function toggle() {
  if (isOpen.value) {
    close();
    return;
  }
  void openSelect();
}

function selectOption(option: SelectOption) {
  emit('update:modelValue', option.value);
  close();
}

function selectActive() {
  const option = filteredOptions.value[activeIndex.value] ?? filteredOptions.value[0];
  if (option) {
    selectOption(option);
  }
}

function onTriggerKeydown(event: KeyboardEvent) {
  if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
    event.preventDefault();
    if (!isOpen.value) {
      void openSelect();
    } else {
      focusOption(activeIndex.value + (event.key === 'ArrowDown' ? 1 : -1));
    }
    return;
  }
  if (event.key === 'Enter' || event.key === ' ') {
    event.preventDefault();
    if (isOpen.value) {
      selectActive();
    } else {
      void openSelect();
    }
    return;
  }
  if (event.key === 'Escape' && isOpen.value) {
    event.preventDefault();
    close();
  }
}

function onSearchKeydown(event: KeyboardEvent) {
  if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
    event.preventDefault();
    focusOption(activeIndex.value + (event.key === 'ArrowDown' ? 0 : -1));
    return;
  }
  if (event.key === 'Enter') {
    event.preventDefault();
    selectActive();
    return;
  }
  if (event.key === 'Escape') {
    event.preventDefault();
    close();
    return;
  }
  if (event.key === 'Tab') {
    close(false);
  }
}

function onOptionKeydown(event: KeyboardEvent, index: number) {
  if (event.key === 'ArrowDown') {
    event.preventDefault();
    focusOption(index + 1);
    return;
  }
  if (event.key === 'ArrowUp') {
    event.preventDefault();
    focusOption(index - 1);
    return;
  }
  if (event.key === 'Home') {
    event.preventDefault();
    focusOption(0);
    return;
  }
  if (event.key === 'End') {
    event.preventDefault();
    focusOption(filteredOptions.value.length - 1);
    return;
  }
  if (event.key === 'Enter' || event.key === ' ') {
    event.preventDefault();
    const option = filteredOptions.value[index];
    if (option) {
      selectOption(option);
    }
    return;
  }
  if (event.key === 'Escape') {
    event.preventDefault();
    close();
    return;
  }
  if (event.key === 'Tab') {
    close(false);
  }
}

function handlePointerDown(event: PointerEvent) {
  if (!isOpen.value || !(event.target instanceof Node)) {
    return;
  }
  if (triggerRef.value?.contains(event.target) || panelRef.value?.contains(event.target)) {
    return;
  }
  close(false);
}

function handleViewportChange() {
  if (isOpen.value) {
    updatePosition();
  }
}

onMounted(() => {
  document.addEventListener('pointerdown', handlePointerDown);
  window.addEventListener('resize', handleViewportChange);
  window.addEventListener('scroll', handleViewportChange, true);
});

onBeforeUnmount(() => {
  document.removeEventListener('pointerdown', handlePointerDown);
  window.removeEventListener('resize', handleViewportChange);
  window.removeEventListener('scroll', handleViewportChange, true);
});
</script>
