<template>
  <main
    class="wp-login-page relative flex h-full w-full flex-col items-center justify-center overflow-hidden p-4 md:p-8"
  >
    <AuroraBackground class="-z-10" />

    <Error v-if="errorMessage" class="relative z-10 w-full md:w-3xl">
      <span class="whitespace-pre">{{ errorMessage }}</span>
      <span v-if="errorDescription" class="mt-1 whitespace-pre">{{ errorDescription }}</span>
      <a
        v-if="errorUri"
        :href="errorUri"
        target="_blank"
        class="text-wp-link-100 hover:text-wp-link-200 mt-1 cursor-pointer"
      >
        <span>{{ errorUri }}</span>
      </a>
    </Error>

    <StarBorder
      as="div"
      color="#f66008"
      speed="8s"
      :thickness="2"
      radius="1.5rem"
      class="relative z-10 w-full shadow-[0_40px_120px_-50px_rgba(246,96,8,0.55)] md:w-4xl"
    >
      <div
        class="border-wp-background-300/70 bg-wp-background-100/80 dark:bg-wp-background-200/80 min-h-sm flex w-full flex-col overflow-hidden rounded-3xl border ring-1 ring-black/5 backdrop-blur-xl md:flex-row dark:border-white/10 dark:ring-white/10"
      >
        <div
          class="wp-login-hero relative flex min-h-64 items-center justify-center overflow-hidden md:min-h-[28rem] md:w-1/2"
        >
          <div class="bg-int-wp-primary-400/30 absolute h-64 w-64 rounded-full blur-3xl" />
          <img
            :src="logo"
            class="relative h-56 w-56 object-contain drop-shadow-[0_30px_70px_rgba(246,96,8,0.45)] md:h-72 md:w-72"
            alt="LynxCI"
          />
        </div>

        <div
          class="border-wp-background-300/70 flex flex-1 flex-col justify-center gap-6 p-6 text-center md:border-l md:p-10 md:text-left dark:border-white/10"
        >
          <div class="flex flex-col items-center gap-3 md:items-start">
            <h1 class="text-wp-text-100 text-2xl font-semibold tracking-tight">
              <TextGenerateEffect :words="$t('login_to_lynxci_with')" class="tracking-tight" />
            </h1>
            <div class="from-int-wp-primary-400 to-int-wp-primary-600 h-1 w-12 rounded-full bg-linear-to-r" />
            <ShinyText
              text="BUILD · TEST · DEPLOY"
              :speed="3"
              :spread="90"
              yoyo
              pause-on-hover
              color="var(--wp-text-alt-100)"
              shine-color="var(--color-int-wp-primary-300)"
              class-name="text-[11px] font-semibold tracking-[0.3em]"
            />
          </div>

          <div class="flex flex-col gap-3">
            <ShimmerButton
              v-for="forge in forgesWithNameAndFavicon"
              :key="forge.id"
              background="linear-gradient(135deg, #ff8a3d 0%, #f66008 45%, #b54500 100%)"
              shimmer-color="#ffffff"
              shimmer-size="0.06em"
              border-radius="14px"
              shimmer-duration="2.6s"
              type="button"
              class="group w-full justify-start gap-3 px-4 text-white dark:text-white"
              @click="authenticate(forge.id)"
            >
              <span
                class="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-white/20 bg-white/95 p-1.5 shadow-sm"
              >
                <Icon v-if="forge.type !== 'addon'" :name="forge.icon" class="h-full w-full text-[#242126]" />
                <img
                  v-else-if="forge.favicon && !failedForgeFavicons.has(forge.id)"
                  :src="forge.favicon"
                  :alt="$t('login_to_lynxci_with', { forge: forge.name })"
                  class="h-full w-full object-contain"
                  @error="() => failedForgeFavicons.add(forge.id)"
                />
                <Icon v-else name="repo" class="h-full w-full text-[#242126]" />
              </span>
              <span class="flex min-w-0 flex-col items-start text-left">
                <span class="text-sm font-semibold text-white">{{ forge.name }}</span>
                <span v-if="forge.host" class="max-w-40 truncate text-xs text-white/70">{{ forge.host }}</span>
              </span>
              <Icon
                name="chevron-right"
                class="ml-auto h-5 w-5 text-white/60 transition-transform group-hover:translate-x-0.5"
              />
            </ShimmerButton>
          </div>

          <!-- eslint-disable-next-line @intlify/vue-i18n/no-raw-text -->
          <p class="text-wp-text-alt-100 text-[11px]">Self-hosted CI/CD · Your server, your data</p>
        </div>
      </div>
    </StarBorder>
  </main>
</template>

<script lang="ts" setup>
import { computed, onMounted, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';

import logo from '~/assets/logo.png';
import Error from '~/components/atomic/Error.vue';
import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import AuroraBackground from '~/components/ui/AuroraBackground.vue';
import ShimmerButton from '~/components/ui/ShimmerButton.vue';
import ShinyText from '~/components/ui/ShinyText.vue';
import StarBorder from '~/components/ui/StarBorder.vue';
import TextGenerateEffect from '~/components/ui/TextGenerateEffect.vue';
import useApiClient from '~/compositions/useApiClient';
import useAuthentication from '~/compositions/useAuthentication';
import { useWPTitle } from '~/compositions/useWPTitle';
import type { Forge } from '~/lib/api/types';

const route = useRoute();
const { authenticate } = useAuthentication();
const i18n = useI18n();
const apiClient = useApiClient();

const forges = ref<Forge[]>([]);

const authErrorMessages = {
  oauth_error: i18n.t('oauth_error'),
  internal_error: i18n.t('internal_error'),
  registration_closed: i18n.t('registration_closed'),
  access_denied: i18n.t('access_denied'),
  invalid_state: i18n.t('invalid_state'),
  org_access_denied: i18n.t('org_access_denied'),
};

const errorMessage = ref<string>();
const errorDescription = ref<string>(route.query.error_description as string);
// only link http(s) URIs, anything else (e.g. javascript:) could run code on click
const errorUri = computed(() => {
  const uri = route.query.error_uri as string | undefined;
  return uri?.startsWith('http') ? uri : undefined;
});

onMounted(async () => {
  forges.value = (await apiClient.getForges()) ?? [];

  if (route.query.error) {
    const error = route.query.error as keyof typeof authErrorMessages;
    errorMessage.value = authErrorMessages[error] ?? error;
  }
});

useWPTitle(computed(() => [i18n.t('login')]));

const failedForgeFavicons = ref(new Set<number>()); // Track which favicons failed to load

const forgeIcons: Record<string, IconNames> = {
  github: 'github',
  gitlab: 'gitlab',
  gitea: 'gitea',
  forgejo: 'forgejo',
  bitbucket: 'bitbucket',
  'bitbucket-dc': 'bitbucket-dc',
  addon: 'repo',
};

const forgeLabels: Record<string, string> = {
  github: 'GitHub',
  gitlab: 'GitLab',
  gitea: 'Gitea',
  forgejo: 'Forgejo',
  bitbucket: 'Bitbucket',
  'bitbucket-dc': 'Bitbucket DC',
  addon: 'Addon',
};

const forgesWithNameAndFavicon = computed(() =>
  forges.value.map((forge) => {
    const name = forgeLabels[forge.type] ?? forge.type;
    const icon = forgeIcons[forge.type] ?? 'repo';
    let host = '';
    let favicon: null | string = null;

    if (forge.url || forge.oauth_host) {
      const url = new URL(forge.oauth_host || forge.url);
      host = url.host;
      favicon = `${url.origin}/favicon.ico`;
    }

    return {
      ...forge,
      name,
      host,
      icon,
      favicon,
    };
  }),
);
</script>
