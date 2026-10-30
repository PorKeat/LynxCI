<template>
  <div
    class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 overflow-hidden rounded-xl border backdrop-blur dark:border-white/10"
    :style="{ '--table-cols': columnStyles }"
  >
    <div class="wp-table-head">
      <span v-for="column in columns" :key="column.key" :class="column.align === 'right' ? 'text-right' : ''">
        {{ column.label }}
      </span>
    </div>
    <slot />
  </div>
</template>

<script lang="ts" setup>
import { computed } from 'vue';

export interface TableColumn {
  key: string;
  label: string;
  width?: string;
  align?: 'left' | 'right';
}

const props = defineProps<{
  columns: TableColumn[];
}>();

const columnStyles = computed(() => props.columns.map((column) => column.width ?? 'minmax(0,1fr)').join(' '));
</script>
