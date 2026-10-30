<template>
  <div
    class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 w-full overflow-hidden rounded-xl border backdrop-blur dark:border-white/10"
  >
    <component
      :is="collapsable ? 'button' : 'div'"
      v-if="title"
      type="button"
      class="text-wp-text-100 bg-wp-control-neutral-100/50 border-wp-background-400/50 flex w-full items-center gap-2 border-b px-4 py-3 text-left text-sm font-semibold transition-colors dark:border-white/5 dark:bg-white/5"
      :class="{ 'hover:bg-wp-control-neutral-100/80 cursor-pointer dark:hover:bg-white/10': collapsable }"
      :aria-expanded="collapsable ? !collapsed : undefined"
      @click="toggle"
    >
      <Icon
        v-if="collapsable"
        name="chevron-right"
        class="text-wp-text-alt-100 h-4 w-4 min-w-4 transition-transform duration-150"
        :class="{ 'rotate-90 transform': !collapsed }"
      />
      {{ title }}
    </component>
    <div
      :class="{
        'max-h-auto': !collapsed,
        'max-h-0': collapsed,
      }"
      class="transition-height overflow-hidden duration-150"
    >
      <div class="text-wp-text-100 w-full p-4">
        <slot />
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed, ref } from 'vue';

import Icon from '~/components/atomic/Icon.vue';

const props = defineProps<{
  title?: string;
  collapsable?: boolean;
  collapsedByDefault?: boolean;
}>();

/**
 * _collapsed is used to store the internal state of the panel, but is
 * ignored if the panel is not collapsable.
 */
const _collapsed = ref(props.collapsedByDefault || false);

const collapsed = computed(() => props.collapsable && _collapsed.value);

function toggle() {
  if (props.collapsable) {
    _collapsed.value = !_collapsed.value;
  }
}
</script>
