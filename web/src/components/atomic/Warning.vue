<template>
  <div
    class="border-wp-state-warn-100/30 bg-wp-state-warn-100/10 text-wp-text-100 flex items-start gap-3 rounded-xl border p-3.5 text-sm"
  >
    <Icon v-if="!textOnly" name="alert" class="text-wp-state-warn-100 h-5 w-5 shrink-0" />
    <slot>
      <span class="font-medium whitespace-pre-wrap">{{ text }}</span>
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
