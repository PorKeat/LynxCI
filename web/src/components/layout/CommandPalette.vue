<template>
  <div
    v-if="isOpen"
    class="fixed inset-0 z-[60] flex items-start justify-center bg-black/60 px-4 pt-[10vh] backdrop-blur-sm"
    @click.self="close"
  >
    <div
      role="dialog"
      aria-modal="true"
      :aria-label="$t('command_palette.title')"
      class="border-wp-background-400/70 bg-wp-background-100/95 dark:bg-wp-background-300/95 w-full max-w-2xl overflow-hidden rounded-2xl border shadow-2xl backdrop-blur-xl dark:border-white/10"
    >
      <div class="border-wp-background-400/50 flex items-center gap-2 border-b px-4 py-3 dark:border-white/5">
        <Icon name="search" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
        <input
          ref="input"
          v-model="query"
          type="text"
          class="text-wp-text-100 placeholder:text-wp-text-alt-100 min-w-0 flex-1 bg-transparent text-sm outline-none"
          :placeholder="$t('command_palette.placeholder')"
          :aria-label="$t('command_palette.placeholder')"
          @keydown="onKeydown"
        />
        <kbd
          class="border-wp-background-400/70 bg-wp-control-neutral-100/60 text-wp-text-alt-100 hidden rounded-md border px-1.5 py-0.5 text-[10px] sm:block dark:border-white/10 dark:bg-white/5"
        >
          {{ shortcut }}
        </kbd>
        <button
          type="button"
          class="text-wp-text-alt-100 hover:text-wp-text-100 flex h-7 w-7 items-center justify-center rounded-md transition-colors"
          :title="$t('command_palette.close')"
          :aria-label="$t('command_palette.close')"
          @click="close"
        >
          <Icon name="close" class="h-4 w-4" />
        </button>
      </div>

      <div class="max-h-[60vh] overflow-y-auto p-2">
        <template v-for="section in grouped" :key="section.group">
          <div class="text-wp-text-alt-100 px-2 pt-2 pb-1 text-[10px] font-semibold tracking-wider uppercase">
            {{ section.group }}
          </div>
          <button
            v-for="item in section.items"
            :key="item.id"
            type="button"
            class="flex w-full items-center gap-3 rounded-xl px-2 py-2 text-left transition-colors"
            :class="
              filtered.indexOf(item) === activeIndex
                ? 'bg-wp-control-neutral-100/80 text-wp-text-100 dark:bg-white/10'
                : 'text-wp-text-100 hover:bg-wp-control-neutral-100/60 dark:hover:bg-white/5'
            "
            @mouseenter="setActive(item)"
            @click="select(item)"
          >
            <span
              class="bg-wp-control-neutral-200/60 text-wp-text-alt-100 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg dark:bg-white/5"
            >
              <Icon :name="item.icon" class="h-4 w-4" />
            </span>
            <span class="min-w-0 flex-1">
              <span class="block truncate text-sm font-medium">{{ item.label }}</span>
              <span v-if="item.subtitle" class="text-wp-text-alt-100 block truncate text-[11px]">
                {{ item.subtitle }}
              </span>
            </span>
            <Icon name="chevron-right" class="text-wp-text-alt-100 h-4 w-4 shrink-0" />
          </button>
        </template>

        <div v-if="filtered.length === 0" class="text-wp-text-alt-100 flex flex-col items-center gap-2 p-8 text-sm">
          <Icon name="search" class="h-6 w-6" />
          {{ $t('command_palette.no_results') }}
        </div>
      </div>

      <div
        class="border-wp-background-400/50 text-wp-text-alt-100 hidden items-center gap-4 border-t px-4 py-2 text-[10px] sm:flex dark:border-white/5"
      >
        <span>{{ $t('command_palette.hint_navigate') }}</span>
        <span>{{ $t('command_palette.hint_select') }}</span>
        <span>{{ $t('command_palette.hint_close') }}</span>
      </div>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { onKeyStroke } from '@vueuse/core';
import { computed, nextTick, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import type { RouteLocationRaw } from 'vue-router';
import { useRouter } from 'vue-router';

import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import useCommandPalette from '~/compositions/useCommandPalette';
import useConfig from '~/compositions/useConfig';
import useUserConfig from '~/compositions/useUserConfig';
import { useRepoStore } from '~/store/repos';

interface CommandItem {
  id: string;
  label: string;
  group: string;
  icon: IconNames;
  subtitle?: string;
  to?: RouteLocationRaw;
  href?: string;
  action?: () => void;
}

const router = useRouter();
const { t } = useI18n();
const { isOpen, close, toggle } = useCommandPalette();
const { user, enableSwagger, rootPath } = useConfig();
const { userConfig, setUserConfig } = useUserConfig();
const repoStore = useRepoStore();

const query = ref('');
const activeIndex = ref(0);
const input = ref<HTMLInputElement>();
const shortcut = navigator.userAgent.includes('Mac') ? '⌘K' : 'Ctrl K';

const focusMode = computed(() => userConfig.value.focusMode);
const density = computed(() => userConfig.value.density);

function toggleFocus() {
  setUserConfig('focusMode', !focusMode.value);
}

function toggleDensity() {
  setUserConfig('density', density.value === 'compact' ? 'comfortable' : 'compact');
}

const commands = computed<CommandItem[]>(() => {
  const navigation = t('command_palette.navigation');
  const repositories = t('command_palette.repositories');
  const actions = t('command_palette.actions');

  const items: CommandItem[] = [
    {
      id: 'repos',
      label: t('repositories.title'),
      group: navigation,
      icon: 'list-group',
      to: { name: 'repos' },
    },
    {
      id: 'repo-add',
      label: t('repo.add'),
      group: navigation,
      icon: 'plus',
      to: { name: 'repo-add' },
    },
    ...(user?.admin
      ? [
          {
            id: 'admin',
            label: t('admin.settings.settings'),
            group: navigation,
            icon: 'settings' as IconNames,
            to: { name: 'admin-settings' } as RouteLocationRaw,
          },
        ]
      : []),
    {
      id: 'user',
      label: t('user.settings.settings'),
      group: navigation,
      icon: 'user',
      to: { name: 'user' },
    },
    {
      id: 'docs',
      label: t('docs'),
      group: navigation,
      icon: 'question',
      href: 'https://lynx-ci.org/',
    },
    {
      id: 'about',
      label: t('about.title'),
      group: navigation,
      icon: 'info',
      to: { name: 'about' },
    },
    ...(enableSwagger
      ? [
          {
            id: 'api',
            label: t('api'),
            group: navigation,
            icon: 'console' as IconNames,
            href: `${rootPath}/swagger/index.html`,
          },
        ]
      : []),
  ];

  if (user) {
    items.push(
      ...repoStore.ownedRepos.map((repo) => ({
        id: `repo-${repo.id}`,
        label: repo.full_name,
        subtitle: repo.default_branch,
        group: repositories,
        icon: 'repo' as IconNames,
        to: { name: 'repo', params: { repoId: repo.id } } as RouteLocationRaw,
      })),
    );
  }

  items.push(
    {
      id: 'focus-mode',
      label: focusMode.value ? t('workspace.exit_focus_mode') : t('workspace.focus_mode'),
      group: actions,
      icon: 'fullscreen',
      action: toggleFocus,
    },
    {
      id: 'density',
      label: density.value === 'compact' ? t('workspace.comfortable_mode') : t('workspace.compact_mode'),
      group: actions,
      icon: 'list',
      action: toggleDensity,
    },
  );

  if (user) {
    items.push({
      id: 'logout',
      label: t('logout'),
      group: actions,
      icon: 'turn-off',
      href: `${rootPath}/logout`,
    });
  }

  return items;
});

const filtered = computed(() => {
  const search = query.value.trim().toLowerCase();
  if (!search) {
    return commands.value;
  }
  return commands.value.filter((item) =>
    `${item.label} ${item.subtitle ?? ''} ${item.group}`.toLowerCase().includes(search),
  );
});

const grouped = computed(() => {
  const groups = new Map<string, CommandItem[]>();
  filtered.value.forEach((item) => {
    const items = groups.get(item.group) ?? [];
    items.push(item);
    groups.set(item.group, items);
  });
  return [...groups.entries()].map(([group, items]) => ({ group, items }));
});

watch(query, () => {
  activeIndex.value = 0;
});

watch(isOpen, async (open) => {
  if (!open) {
    return;
  }
  query.value = '';
  activeIndex.value = 0;
  if (user && repoStore.ownedRepoIds.length === 0) {
    try {
      await repoStore.loadRepos();
    } catch {
      // The palette still offers navigation and actions.
    }
  }
  await nextTick();
  input.value?.focus();
});

function setActive(item: CommandItem) {
  activeIndex.value = filtered.value.indexOf(item);
}

function select(item: CommandItem | undefined) {
  if (!item) {
    return;
  }
  close();
  if (item.to) {
    void router.push(item.to);
    return;
  }
  if (item.href) {
    window.open(item.href, '_blank', 'noopener,noreferrer');
    return;
  }
  item.action?.();
}

function onKeydown(event: KeyboardEvent) {
  if (event.key === 'ArrowDown') {
    event.preventDefault();
    if (filtered.value.length > 0) {
      activeIndex.value = (activeIndex.value + 1) % filtered.value.length;
    }
    return;
  }
  if (event.key === 'ArrowUp') {
    event.preventDefault();
    if (filtered.value.length > 0) {
      activeIndex.value = (activeIndex.value - 1 + filtered.value.length) % filtered.value.length;
    }
    return;
  }
  if (event.key === 'Enter') {
    event.preventDefault();
    select(filtered.value[activeIndex.value]);
  }
}

onKeyStroke('k', (event) => {
  if ((event.metaKey || event.ctrlKey) && !event.altKey) {
    event.preventDefault();
    toggle();
  }
});

onKeyStroke('Escape', () => {
  if (isOpen.value) {
    close();
  }
});
</script>
