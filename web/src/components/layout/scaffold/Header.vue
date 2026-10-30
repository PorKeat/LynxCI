<template>
  <header
    class="text-wp-text-100 border-wp-background-400/60 bg-wp-background-100/85 dark:bg-wp-background-300/85 sticky top-0 z-20 border-b backdrop-blur-xl dark:border-white/5"
    :class="{ 'md:px-4': fullWidth }"
  >
    <Container :full-width="fullWidth" class="relative py-0!">
      <div>
        <div class="flex w-full flex-col gap-2 py-3 md:flex-row md:items-center md:justify-between md:gap-10">
          <div
            class="flex min-h-10 content-start items-center"
            :class="{
              'md:flex-1': searchBoxPresent,
            }"
          >
            <IconButton
              v-if="goBack"
              icon="back"
              :title="$t('back')"
              class="md:display-unset mr-2 hidden h-8 w-8 shrink-0 md:justify-between"
              :class="{ 'lg:hidden!': hideBackOnLarge }"
              @click="goBack"
            />
            <h1
              class="text-wp-text-100 flex min-w-0 items-center gap-x-2 text-lg font-semibold tracking-tight md:text-xl"
            >
              <slot name="title" />
            </h1>
          </div>
          <div
            v-if="searchBoxPresent"
            class="border-wp-background-400/70 bg-wp-background-100/70 focus-within:border-int-wp-primary-400/70 relative order-3 h-9 w-full grow rounded-lg border backdrop-blur-sm transition-colors dark:border-white/10 dark:bg-white/5"
          >
            <Icon
              name="search"
              class="text-wp-text-alt-100 pointer-events-none absolute top-1/2 left-3 z-10 h-4 w-4 -translate-y-1/2"
            />
            <TextField
              class="h-9 w-full rounded-lg! border-transparent! bg-transparent! pr-3! pl-9! focus-visible:border-transparent!"
              :aria-label="$t('search')"
              :placeholder="$t('search')"
              :model-value="search"
              @update:model-value="(value: string) => $emit('update:search', value)"
            />
          </div>
          <div
            v-if="$slots.headerActions"
            class="flex flex-wrap items-center gap-x-2 gap-y-2 md:flex-nowrap md:justify-end"
            :class="{
              'md:flex-1': searchBoxPresent,
            }"
          >
            <slot name="headerActions" />
          </div>
        </div>

        <div v-if="enableTabs" class="flex flex-col gap-3 py-2 md:flex-row md:items-center md:justify-between md:py-0">
          <Tabs class="order-2 md:order-none" />
          <div v-if="$slots.headerActions" class="flex flex-wrap content-start md:justify-end">
            <slot name="tabActions" />
          </div>
        </div>
      </div>
    </Container>
  </header>
</template>

<script setup lang="ts">
import { computed } from 'vue';

import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import TextField from '~/components/form/TextField.vue';
import Container from '~/components/layout/Container.vue';

import Tabs from './Tabs.vue';

const props = defineProps<{
  goBack?: () => void;
  hideBackOnLarge?: boolean;
  enableTabs?: boolean;
  search?: string;
  fullWidth?: boolean;
}>();

defineEmits<{
  (event: 'update:search', query: string): void;
}>();

const searchBoxPresent = computed(() => props.search !== undefined);
</script>
