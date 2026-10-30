<template>
  <span
    class="bg-int-wp-primary-400/15 text-int-wp-primary-400 ring-int-wp-primary-400/20 inline-block min-w-5 rounded-full px-2 py-0.5 text-center text-[11px] leading-4 font-semibold ring-1"
  >
    {{ value }}
  </span>
</template>

<script lang="ts" setup>
defineProps<{
  value?: string | number;
}>();
</script>
