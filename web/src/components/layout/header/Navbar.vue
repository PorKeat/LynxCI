<template>
  <nav class="wp-navbar flex h-14 items-center gap-3 px-3 text-white sm:px-4">
    <button
      v-if="!focusMode"
      type="button"
      class="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border border-white/10 bg-white/5 text-white/70 transition-colors hover:bg-white/10 hover:text-white lg:hidden"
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
      class="flex shrink-0 items-center gap-2 rounded-lg px-1.5 py-1 transition-colors hover:bg-white/5"
    >
      <img :src="logoMark" class="h-8 w-8 drop-shadow-[0_4px_14px_rgba(246,96,8,0.45)]" alt="LynxCI" />
      <span class="hidden items-center gap-2 sm:flex">
        <span class="text-sm font-semibold tracking-tight text-white">{{ brandName }}</span>
        <span
          v-if="version?.currentShort"
          :title="version?.current"
          class="rounded-full border border-white/10 bg-white/5 px-1.5 py-0.5 text-[10px] font-medium text-white/50"
        >
          {{ version.currentShort }}
        </span>
      </span>
    </router-link>

    <span class="hidden h-5 w-px bg-white/10 sm:block" />

    <button
      type="button"
      class="hidden h-9 max-w-lg min-w-0 flex-1 items-center gap-2 rounded-lg border border-white/10 bg-white/5 px-3 text-left text-xs text-white/50 transition-colors hover:border-white/20 hover:bg-white/10 hover:text-white/80 md:flex"
      :title="$t('command_palette.trigger')"
      :aria-label="$t('command_palette.trigger')"
      @click="openPalette"
    >
      <Icon name="search" class="h-4 w-4 shrink-0" />
      <span class="min-w-0 flex-1 truncate">{{ $t('command_palette.trigger') }}</span>
      <kbd class="rounded border border-white/10 bg-white/5 px-1.5 py-0.5 text-[10px] text-white/40">
        {{ shortcut }}
      </kbd>
    </button>

    <div class="ml-auto flex min-w-0 items-center gap-2">
      <button
        type="button"
        class="flex h-8 w-8 items-center justify-center rounded-lg text-white/60 transition-colors hover:bg-white/10 hover:text-white md:hidden"
        :title="$t('command_palette.trigger')"
        :aria-label="$t('command_palette.trigger')"
        @click="openPalette"
      >
        <Icon name="search" class="h-4 w-4" />
      </button>

      <router-link
        v-if="user"
        :to="{ name: 'user' }"
        class="flex items-center gap-2 rounded-lg px-1.5 py-1 transition-colors hover:bg-white/5"
        :title="$t('user.settings.settings')"
      >
        <span class="hidden max-w-32 truncate text-xs font-medium text-white/80 md:block">{{ user.login }}</span>
        <img
          v-if="user.avatar_url && !avatarFailed"
          class="h-8 w-8 shrink-0 rounded-full object-cover ring-1 ring-white/15"
          :src="user.avatar_url"
          alt=""
          @error="avatarFailed = true"
        />
        <span
          v-else
          class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/10 text-xs font-semibold text-white/80"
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

import logoMark from '~/assets/logo-mark.png';
import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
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
