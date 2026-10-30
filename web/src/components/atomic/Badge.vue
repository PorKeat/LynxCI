<template>
  <span class="inline-flex items-center text-[11px] font-medium">
    <span
      v-if="label"
      class="border-wp-background-400/60 bg-wp-background-100/60 text-wp-text-alt-100 rounded-l-full border py-0.5 pr-1.5 pl-2 whitespace-nowrap dark:border-white/10 dark:bg-white/5"
      :class="{
        'rounded-r-full pr-2': !value,
      }"
    >
      {{ label }}
    </span>
    <span
      v-if="value"
      class="border-int-wp-primary-400/20 bg-int-wp-primary-400/10 text-int-wp-primary-400 rounded-r-full border py-0.5 pr-2 pl-1.5 whitespace-nowrap"
      :class="{
        'rounded-l-full pl-2': !label,
      }"
    >
      {{ value }}
    </span>
  </span>
</template>

<script lang="ts" setup>
defineProps<{
  label?: string;
  value?: string | number;
}>();
</script>
