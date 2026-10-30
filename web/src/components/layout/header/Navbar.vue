<template>
  <nav class="wp-navbar flex items-center gap-2 px-3 py-2 text-white">
    <router-link
      :to="{ name: 'home' }"
      class="hover:bg-wp-control-neutral-100/10 flex items-center gap-2 rounded-lg px-2 py-1 transition-colors"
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

    <button
      type="button"
      class="ml-2 hidden h-9 max-w-md min-w-0 flex-1 items-center gap-2 rounded-lg border border-white/10 bg-white/5 px-3 text-left text-xs text-white/50 transition-colors hover:border-white/20 hover:bg-white/10 hover:text-white/80 md:flex"
      @click="openPalette"
    >
      <Icon name="search" class="h-4 w-4 shrink-0" />
      <span class="min-w-0 flex-1 truncate">{{ $t('command_palette.trigger') }}</span>
      <kbd class="rounded border border-white/10 bg-white/5 px-1.5 py-0.5 text-[10px] text-white/40">{{
        shortcut
      }}</kbd>
    </button>

    <div class="ml-auto flex items-center gap-1">
      <IconButton
        v-if="user?.admin"
        class="navbar-icon relative"
        :title="$t('settings')"
        :to="{ name: 'admin-settings' }"
      >
        <Icon name="settings" />
        <div
          v-if="version?.needsUpdate"
          class="bg-wp-error-100 absolute top-1.5 right-1.5 h-2.5 w-2.5 rounded-full ring-2 ring-[#1b181d]"
        />
      </IconButton>

      <ActivePipelines v-if="user" class="navbar-icon p-1.5!" />

      <IconButton
        :title="focusMode ? $t('workspace.exit_focus_mode') : $t('workspace.focus_mode')"
        :icon="focusMode ? 'exit-fullscreen' : 'fullscreen'"
        class="navbar-icon hidden sm:flex"
        @click="toggleFocus"
      />

      <IconButton v-if="user" :to="{ name: 'user' }" :title="$t('user.settings.settings')" class="navbar-icon p-1!">
        <img
          v-if="user && user.avatar_url && !avatarFailed"
          class="h-full w-full rounded-full object-cover ring-1 ring-white/20"
          :src="`${user.avatar_url}`"
          alt=""
          @error="avatarFailed = true"
        />
        <span v-else class="text-xs font-semibold text-white/80">
          {{ user?.login?.charAt(0).toUpperCase() }}
        </span>
      </IconButton>
      <Button v-else :text="$t('login')" :to="{ name: 'login' }" color="primary" class="ml-1" @click="saveRedirect" />
    </div>
  </nav>
</template>

<script lang="ts" setup>
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';

import logoMark from '~/assets/logo-mark.png';
import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import useAuthentication from '~/compositions/useAuthentication';
import useCommandPalette from '~/compositions/useCommandPalette';
import useUserConfig from '~/compositions/useUserConfig';
import { useVersion } from '~/compositions/useVersion';

import ActivePipelines from './ActivePipelines.vue';

const version = useVersion();
const route = useRoute();
const authentication = useAuthentication();
const { user } = authentication;
const { open: openPalette } = useCommandPalette();
const { userConfig, setUserConfig } = useUserConfig();
const brandName = 'LynxCI';
const avatarFailed = ref(false);
const shortcut = navigator.userAgent.includes('Mac') ? '⌘K' : 'Ctrl K';
const focusMode = computed(() => userConfig.value.focusMode);

function toggleFocus() {
  setUserConfig('focusMode', !focusMode.value);
}

function saveRedirect() {
  setUserConfig('redirectUrl', route.fullPath);
}
</script>

<style scoped>
@reference '~/tailwind.css';

.navbar-icon {
  @apply flex h-9 w-9 items-center justify-center rounded-lg p-2 text-white/70 transition-colors hover:bg-white/10 hover:text-white;
}

.navbar-icon :deep(svg) {
  @apply h-full w-full;
}
</style>
