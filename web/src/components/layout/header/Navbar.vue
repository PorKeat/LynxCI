<template>
  <nav class="wp-navbar text-wp-text-100 flex h-14 items-center gap-3 px-3 sm:px-4 dark:text-white">
    <button
      v-if="!focusMode"
      type="button"
      class="border-wp-background-400/60 bg-wp-background-100/70 text-wp-text-alt-100 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border transition-colors lg:hidden dark:border-white/10 dark:bg-white/5 dark:text-white/70 dark:hover:bg-white/10 dark:hover:text-white"
      :title="$t('workspace.open_menu')"
      :aria-label="$t('workspace.open_menu')"
      aria-controls="workspace-sidebar"
      :aria-expanded="mobileSidebarOpen"
      @click="toggleMobileSidebar"
    >
      <Icon name="menu" class="h-4 w-4" />
    </button>

    <router-link
      :to="{ name: 'home' }"
      class="hover:bg-wp-control-neutral-100/70 flex shrink-0 items-center gap-2 rounded-lg px-1.5 py-1 transition-colors dark:hover:bg-white/5"
    >
      <img :src="logo" class="h-11 w-auto drop-shadow-[0_4px_14px_rgba(246,96,8,0.45)]" alt="LynxCI" />
      <span class="hidden items-center gap-2 sm:flex">
        <span class="text-wp-text-100 text-sm font-semibold tracking-tight dark:text-white">{{ brandName }}</span>
        <span
          v-if="version?.currentShort"
          :title="version?.current"
          class="border-wp-background-400/60 bg-wp-background-100/70 text-wp-text-alt-100 rounded-full border px-1.5 py-0.5 text-[10px] font-medium dark:border-white/10 dark:bg-white/5 dark:text-white/50"
        >
          {{ version.currentShort }}
        </span>
      </span>
    </router-link>

    <span class="bg-wp-background-400/60 hidden h-5 w-px sm:block dark:bg-white/10" />

    <button
      type="button"
      class="border-wp-background-400/60 bg-wp-background-100/70 text-wp-text-alt-100 hover:border-int-wp-primary-400/40 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 hidden h-9 max-w-lg min-w-0 flex-1 items-center gap-2 rounded-lg border px-3 text-left text-xs transition-colors md:flex dark:border-white/10 dark:bg-white/5 dark:text-white/50 dark:hover:border-white/20 dark:hover:bg-white/10 dark:hover:text-white/80"
      :title="$t('command_palette.trigger')"
      :aria-label="$t('command_palette.trigger')"
      @click="openPalette"
    >
      <Icon name="search" class="h-4 w-4 shrink-0" />
      <span class="min-w-0 flex-1 truncate">{{ $t('command_palette.trigger') }}</span>
      <kbd
        class="border-wp-background-400/60 bg-wp-background-100/70 text-wp-text-alt-100 rounded border px-1.5 py-0.5 text-[10px] dark:border-white/10 dark:bg-white/5 dark:text-white/40"
      >
        {{ shortcut }}
      </kbd>
    </button>

    <div class="ml-auto flex min-w-0 items-center gap-2">
      <ActivePipelines v-if="user" />
      <button
        type="button"
        class="text-wp-text-alt-100 hover:bg-wp-control-neutral-100/70 hover:text-wp-text-100 flex h-8 w-8 items-center justify-center rounded-lg transition-colors md:hidden dark:text-white/60 dark:hover:bg-white/10 dark:hover:text-white"
        :title="$t('command_palette.trigger')"
        :aria-label="$t('command_palette.trigger')"
        @click="openPalette"
      >
        <Icon name="search" class="h-4 w-4" />
      </button>

      <router-link
        v-if="user"
        :to="{ name: 'user' }"
        class="hover:bg-wp-control-neutral-100/70 flex items-center gap-2 rounded-lg px-1.5 py-1 transition-colors dark:hover:bg-white/5"
        :title="$t('user.settings.settings')"
      >
        <span class="text-wp-text-100 hidden max-w-32 truncate text-xs font-medium md:block dark:text-white/80">
          {{ user.login }}
        </span>
        <img
          v-if="user.avatar_url && !avatarFailed"
          class="ring-wp-background-400/60 h-8 w-8 shrink-0 rounded-full object-cover ring-1 dark:ring-white/15"
          :src="user.avatar_url"
          alt=""
          @error="avatarFailed = true"
        />
        <span
          v-else
          class="bg-wp-control-neutral-200/70 text-wp-text-100 flex h-8 w-8 shrink-0 items-center justify-center rounded-full text-xs font-semibold dark:bg-white/10 dark:text-white/80"
        >
          {{ user?.login?.charAt(0).toUpperCase() }}
        </span>
      </router-link>
      <Button v-else :text="$t('login')" :to="{ name: 'login' }" color="primary" @click="saveRedirect" />
    </div>
  </nav>
</template>

<script lang="ts" setup>
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';

import logo from '~/assets/logo.png';
import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import ActivePipelines from '~/components/layout/header/ActivePipelines.vue';
import useAuthentication from '~/compositions/useAuthentication';
import useCommandPalette from '~/compositions/useCommandPalette';
import useMobileSidebar from '~/compositions/useMobileSidebar';
import useUserConfig from '~/compositions/useUserConfig';
import { useVersion } from '~/compositions/useVersion';

const version = useVersion();
const route = useRoute();
const authentication = useAuthentication();
const { user } = authentication;
const { open: openPalette } = useCommandPalette();
const { isOpen: mobileSidebarOpen, toggle: toggleMobileSidebar } = useMobileSidebar();
const { userConfig, setUserConfig } = useUserConfig();
const brandName = 'LynxCI';
const avatarFailed = ref(false);
const shortcut = navigator.userAgent.includes('Mac') ? '⌘K' : 'Ctrl K';
const focusMode = computed(() => userConfig.value.focusMode);

function saveRedirect() {
  setUserConfig('redirectUrl', route.fullPath);
}
</script>
