<template>
  <!-- Main tabs container -->
  <div ref="tabsViewportRef" class="flex min-w-0 flex-auto">
    <div
      ref="tabsRef"
      class="border-wp-background-400/60 bg-wp-background-200/60 flex w-fit max-w-full min-w-0 items-center gap-1 rounded-xl border p-1 backdrop-blur dark:border-white/10 dark:bg-white/5"
    >
      <router-link
        v-for="tab in visibleTabs"
        :key="tab.title"
        :to="tab.to"
        class="text-wp-text-alt-100 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 flex cursor-pointer items-center rounded-lg px-3 py-1.5 text-sm font-medium whitespace-nowrap transition-colors"
        :active-class="tab.matchChildren ? activeTabClass : ''"
        :exact-active-class="tab.matchChildren ? '' : activeTabClass"
      >
        <span class="flex items-center gap-2">
          <Icon v-if="tab.icon" :name="tab.icon" :class="tab.iconClass" class="h-4 w-4 shrink-0" />
          <span>{{ tab.title }}</span>
          <CountBadge v-if="tab.count" :value="tab.count" />
        </span>
      </router-link>

      <!-- Overflow dropdown -->
      <div v-if="hiddenTabs.length" class="relative py-1">
        <IconButton icon="dots" class="tabs-more-button h-8 w-8" @click="toggleDropdown" />

        <div
          v-if="isDropdownOpen"
          class="tabs-dropdown border-wp-background-400/70 bg-wp-background-100/95 dark:bg-wp-background-200/95 absolute z-20 mt-2 rounded-xl border p-1 shadow-xl backdrop-blur dark:border-white/10"
          :class="[visibleTabs.length === 0 ? 'left-0' : 'right-0']"
        >
          <router-link
            v-for="tab in hiddenTabs"
            :key="tab.title"
            :to="tab.to"
            class="block w-full rounded-lg p-1 text-left whitespace-nowrap"
            @click="isDropdownOpen = false"
          >
            <span
              class="hover:bg-wp-control-neutral-100 flex w-full min-w-20 flex-row items-center gap-2 rounded-md px-2 py-1 dark:hover:bg-white/10"
            >
              <Icon v-if="tab.icon" :name="tab.icon" :class="tab.iconClass" class="h-4 w-4 shrink-0" />
              <span>{{ tab.title }}</span>
            </span>
          </router-link>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue';

import CountBadge from '~/components/atomic/CountBadge.vue';
import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import { useTabsClient } from '~/compositions/useTabs';

const { tabs } = useTabsClient();
const tabsViewportRef = ref<HTMLElement | null>(null);
const tabsRef = ref<HTMLElement | null>(null);
const isDropdownOpen = ref(false);
const visibleCount = ref(tabs.value.length);
const activeTabClass =
  'bg-int-wp-primary-400/10! text-wp-text-100! shadow-sm ring-1 ring-int-wp-primary-400/25 dark:bg-int-wp-primary-400/15!';

const visibleTabs = computed(() => tabs.value.slice(0, visibleCount.value));
const hiddenTabs = computed(() => tabs.value.slice(visibleCount.value));

const toggleDropdown = () => {
  isDropdownOpen.value = !isDropdownOpen.value;
};

const closeDropdown = (event: MouseEvent) => {
  const dropdown = tabsRef.value?.querySelector('.tabs-dropdown');
  const moreButton = tabsRef.value?.querySelector('.tabs-more-button');
  const target = event.target as HTMLElement;

  if (moreButton?.contains(target)) {
    return;
  }

  if (dropdown && !dropdown.contains(target)) {
    isDropdownOpen.value = false;
  }
};

watch(isDropdownOpen, (isOpen) => {
  if (isOpen) {
    window.addEventListener('click', closeDropdown);
  } else {
    window.removeEventListener('click', closeDropdown);
  }
});

const updateVisibleItems = () => {
  visibleCount.value = tabs.value.length;

  nextTick(() => {
    if (!tabsRef.value || !tabsViewportRef.value) {
      return;
    }

    const surfaceStyle = getComputedStyle(tabsRef.value);
    const horizontalPadding =
      Number.parseFloat(surfaceStyle.paddingLeft) + Number.parseFloat(surfaceStyle.paddingRight);
    const horizontalBorder =
      Number.parseFloat(surfaceStyle.borderLeftWidth) + Number.parseFloat(surfaceStyle.borderRightWidth);
    const availableWidth = (tabsViewportRef.value.clientWidth || 0) - horizontalPadding - horizontalBorder;
    const moreButtonWidth = 64; // This need to match 2x the width of the IconButton (w-8)
    const gapWidth = 4; // This need to match the gap between the tabs (gap-1)
    let totalWidth = 0;

    const items = Array.from(tabsRef.value.children);

    for (let i = 0; i < items.length; i++) {
      const itemWidth = items[i].getBoundingClientRect().width;
      totalWidth += itemWidth;
      if (i > 0) totalWidth += gapWidth;

      if (totalWidth > availableWidth - (moreButtonWidth + gapWidth)) {
        visibleCount.value = i;
        return;
      }
    }

    visibleCount.value = tabs.value.length;
  });
};

watch(
  () => tabs.value.length,
  () => {
    nextTick(updateVisibleItems);
  },
);

onMounted(() => {
  const resizeObserver = new ResizeObserver(() => {
    requestAnimationFrame(updateVisibleItems);
  });

  if (tabsViewportRef.value) {
    resizeObserver.observe(tabsViewportRef.value);
  }

  window.addEventListener('resize', updateVisibleItems);

  nextTick(updateVisibleItems);

  onUnmounted(() => {
    resizeObserver.disconnect();
    window.removeEventListener('resize', updateVisibleItems);
    window.removeEventListener('click', closeDropdown);
  });
});
</script>
