<template>
  <div
    class="border-wp-error-100/30 bg-wp-error-100/10 text-wp-error-100 flex items-start gap-3 rounded-xl border p-3.5 text-sm"
  >
    <Icon v-if="!textOnly" name="alert" class="text-wp-error-100 h-5 w-5 shrink-0" />
    <slot>
      <span class="font-medium whitespace-pre">{{ text }}</span>
    </slot>
  </div>
</template>

<script lang="ts" setup>
import Icon from './Icon.vue';

defineProps<{
  textOnly?: boolean;
  text?: string;
}>();
</script>
