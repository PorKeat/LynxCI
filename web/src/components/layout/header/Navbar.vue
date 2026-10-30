<template>
  <nav class="wp-navbar flex items-center gap-3 px-4 py-2 text-white">
    <div class="flex min-w-0 items-center gap-1">
      <router-link
        :to="{ name: 'home' }"
        class="flex items-center gap-2 rounded-lg px-2 py-1 transition-colors hover:bg-white/5"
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

      <div class="ml-1 flex items-center gap-1">
        <router-link
          v-if="user"
          :to="{ name: 'repos' }"
          class="navbar-link"
          :class="{ 'navbar-link-active': isReposActive }"
        >
          <span class="flex md:hidden">{{ $t('repos') }}</span>
          <span class="hidden md:flex">{{ $t('repositories.title') }}</span>
        </router-link>
        <a href="https://lynx-ci.org/" target="_blank" class="navbar-link hidden md:flex">{{ $t('docs') }}</a>
        <a v-if="enableSwagger" :href="apiUrl" target="_blank" class="navbar-link hidden md:flex">{{ $t('api') }}</a>
      </div>
    </div>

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
import useConfig from '~/compositions/useConfig';
import useUserConfig from '~/compositions/useUserConfig';
import { useVersion } from '~/compositions/useVersion';

import ActivePipelines from './ActivePipelines.vue';

const version = useVersion();
const config = useConfig();
const userConfig = useUserConfig();
const route = useRoute();
const authentication = useAuthentication();
const { user } = authentication;
const apiUrl = `${config.rootPath ?? ''}/swagger/index.html`;
const brandName = 'LynxCI';
const avatarFailed = ref(false);
const isReposActive = computed(() => route.path.startsWith('/repos'));

const { enableSwagger } = config;

function saveRedirect() {
  userConfig.setUserConfig('redirectUrl', route.fullPath);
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

.navbar-link {
  @apply relative rounded-lg px-3 py-2 text-sm font-medium text-white/70 transition-colors hover:bg-white/10 hover:text-white;
}

.navbar-link-active {
  @apply bg-white/10 text-white;
}

.navbar-link-active::after {
  position: absolute;
  right: 0.75rem;
  bottom: 0.25rem;
  left: 0.75rem;
  height: 2px;
  border-radius: 9999px;
  background: var(--color-int-wp-primary-400);
  content: '';
}
</style>
