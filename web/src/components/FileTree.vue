<template>
  <div>
    <div
      class="group hover:bg-wp-control-neutral-100/70 flex cursor-pointer items-center gap-2 rounded-lg px-2 py-1.5 transition-colors dark:hover:bg-white/5"
      :class="{ 'font-medium': node.isDirectory }"
      tabindex="0"
      role="button"
      :aria-expanded="node.isDirectory ? !collapsed : undefined"
      :aria-label="node.isDirectory ? `${collapsed ? 'Expand' : 'Collapse'} folder ${node.name}` : `File ${node.name}`"
      @click="collapsed = !collapsed"
      @keydown.enter="collapsed = !collapsed"
      @keydown.space="collapsed = !collapsed"
    >
      <div class="flex w-4 shrink-0 items-center justify-center">
        <Icon
          v-if="node.isDirectory"
          name="chevron-right"
          class="text-wp-text-alt-100 h-4 w-4 transition-transform duration-150"
          :class="{ 'rotate-90 transform': !collapsed }"
        />
      </div>

      <span
        class="flex h-7 w-7 shrink-0 items-center justify-center rounded-md"
        :class="
          node.isDirectory
            ? 'bg-int-wp-primary-400/10 text-int-wp-primary-400'
            : 'bg-wp-control-neutral-200/60 text-wp-text-alt-100 dark:bg-white/5'
        "
      >
        <Icon :name="iconName" class="h-4 w-4" />
      </span>

      <span
        class="text-wp-text-100 group-hover:text-wp-text-100 min-w-0 truncate text-sm"
        :class="{ 'text-wp-text-100': node.isDirectory }"
        :title="node.name"
      >
        {{ node.name }}
      </span>
    </div>

    <div
      v-if="node.isDirectory && !collapsed"
      class="border-wp-background-400/40 mt-1 ml-4 border-l pl-2 transition-all duration-200 dark:border-white/5"
    >
      <FileTree v-for="child in node.children" :key="child.path" :node="child" />
    </div>
  </div>
</template>

<script lang="ts" setup name="FileTreeNode">
import { computed, ref } from 'vue';

import Icon from '~/components/atomic/Icon.vue';

export interface TreeNode {
  name: string;
  path: string;
  isDirectory: boolean;
  children: TreeNode[];
}

const props = defineProps<{
  node: TreeNode;
}>();

const collapsed = ref(false);

const iconName = computed<'folder' | 'folder-open' | 'file'>(() => {
  if (props.node.isDirectory) {
    return collapsed.value ? 'folder' : 'folder-open';
  }
  return 'file';
});
</script>
