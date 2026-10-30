import { computed, shallowRef } from 'vue';
import type { RouteLocationRaw } from 'vue-router';

import type { IconNames } from '~/components/atomic/Icon.vue';

export interface ContextSidebarItem {
  name: string;
  title: string;
  icon: IconNames;
  to: RouteLocationRaw;
  match?: string[];
}

export interface ContextSidebarState {
  title: string;
  items: ContextSidebarItem[];
  goBack: () => void;
}

const state = shallowRef<ContextSidebarState | null>(null);
let owner: symbol | null = null;

export default function useContextSidebar() {
  return {
    context: computed(() => state.value),
    open(token: symbol, value: ContextSidebarState) {
      owner = token;
      state.value = value;
    },
    close(token: symbol) {
      if (owner !== token) {
        return;
      }
      owner = null;
      state.value = null;
    },
  };
}
