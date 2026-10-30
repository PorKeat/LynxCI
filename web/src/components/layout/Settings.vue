<template>
  <Panel>
    <div class="border-wp-background-400/60 mb-5 flex flex-col gap-3 border-b pb-4 dark:border-white/5">
      <div class="flex flex-wrap items-start justify-between gap-3">
        <div class="flex min-w-0 flex-col gap-1">
          <h1 class="text-wp-text-100 flex items-center gap-2 text-lg font-semibold tracking-tight">
            {{ title }}
            <DocsLink v-if="docsUrl" :topic="title" :url="docsUrl" />
          </h1>
          <p v-if="description" class="text-wp-text-alt-100 max-w-3xl text-sm leading-relaxed">{{ description }}</p>
        </div>
        <div v-if="$slots.titleActions" class="flex shrink-0 items-center gap-2">
          <slot name="titleActions" />
        </div>
      </div>

      <div v-if="$slots.headerActions" class="flex flex-wrap items-center gap-2">
        <slot name="headerActions" />
      </div>
      <slot name="headerEnd" />
    </div>

    <slot />
  </Panel>
</template>

<script setup lang="ts">
import DocsLink from '~/components/atomic/DocsLink.vue';
import Panel from '~/components/layout/Panel.vue';

defineProps<{
  title: string;
  description?: string;
  docsUrl?: string;
}>();
</script>
