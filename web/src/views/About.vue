<template>
  <Scaffold>
    <template #title>{{ $t('about.title') }}</template>

    <div class="relative flex flex-col gap-5 pb-10">
      <div
        class="bg-int-wp-primary-400/10 pointer-events-none absolute -top-28 left-1/2 h-56 w-[42rem] -translate-x-1/2 rounded-full blur-3xl"
      />

      <section
        class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 relative overflow-hidden rounded-2xl border p-6 backdrop-blur sm:p-8 dark:border-white/10"
      >
        <div
          class="pointer-events-none absolute inset-0 bg-[radial-gradient(circle_at_top_right,rgba(246,96,8,0.16),transparent_55%)]"
        />
        <div class="relative flex flex-col gap-6 lg:flex-row lg:items-center lg:justify-between">
          <div class="flex items-center gap-4 sm:gap-5">
            <img
              :src="logoMark"
              class="h-16 w-16 shrink-0 drop-shadow-[0_10px_28px_rgba(246,96,8,0.4)] sm:h-20 sm:w-20"
              alt="LynxCI"
            />
            <div class="min-w-0">
              <div class="flex flex-wrap items-center gap-2">
                <h2 class="text-wp-text-100 text-2xl font-bold tracking-tight sm:text-3xl">{{ brandName }}</h2>
                <span
                  class="border-int-wp-primary-400/30 bg-int-wp-primary-400/10 text-int-wp-primary-400 rounded-full border px-2 py-0.5 text-[11px] font-semibold"
                >
                  {{ versionLabel }}
                </span>
              </div>
              <p class="text-wp-text-alt-100 mt-2 max-w-2xl text-sm leading-relaxed">
                {{ $t('about.tagline') }}
              </p>
            </div>
          </div>

          <div class="flex flex-wrap items-center gap-2">
            <a
              :href="sourceUrl"
              target="_blank"
              rel="noopener noreferrer"
              class="border-int-wp-primary-600/70 from-int-wp-primary-400 via-int-wp-primary-500 to-int-wp-primary-600 text-wp-primary-text-100 inline-flex h-9 items-center justify-center gap-2 rounded-lg border bg-linear-to-br px-3.5 text-sm font-medium shadow-[0_8px_20px_-10px_rgba(246,96,8,0.9)] transition-all hover:-translate-y-px hover:brightness-110"
            >
              <Icon name="github" class="h-4 w-4" />
              {{ $t('about.view_source') }}
            </a>
            <a
              href="https://lynx-ci.org/"
              target="_blank"
              rel="noopener noreferrer"
              class="border-wp-background-400/60 bg-wp-background-100/70 text-wp-text-100 hover:border-int-wp-primary-400/40 hover:bg-wp-control-neutral-100/70 dark:bg-wp-background-100/5 inline-flex h-9 items-center justify-center gap-2 rounded-lg border px-3.5 text-sm font-medium transition-colors dark:border-white/10 dark:hover:bg-white/10"
            >
              <Icon name="question" class="h-4 w-4" />
              {{ $t('about.open_docs') }}
            </a>
          </div>
        </div>
      </section>

      <div class="grid gap-4 md:grid-cols-2">
        <section class="about-card">
          <div class="flex items-center gap-2.5">
            <span class="about-icon">
              <Icon name="info" class="h-4 w-4" />
            </span>
            <h3 class="about-heading">{{ $t('about.about_project') }}</h3>
          </div>
          <p class="about-text">{{ $t('about.description') }}</p>
          <div class="mt-4 flex flex-wrap gap-2">
            <span class="about-chip">{{ $t('about.chip_self_hosted') }}</span>
            <span class="about-chip">{{ $t('about.chip_multi_forge') }}</span>
            <span class="about-chip">{{ $t('about.chip_open_source') }}</span>
          </div>
        </section>

        <section class="about-card">
          <div class="flex items-center gap-2.5">
            <span class="about-icon">
              <Icon name="settings" class="h-4 w-4" />
            </span>
            <h3 class="about-heading">{{ $t('about.instance') }}</h3>
          </div>
          <dl class="divide-wp-background-400/50 mt-4 flex flex-col divide-y dark:divide-white/5">
            <div class="flex items-center justify-between gap-4 py-2.5 first:pt-0 last:pb-0">
              <dt class="about-row-label">{{ $t('about.version') }}</dt>
              <dd class="text-wp-text-100 text-xs font-medium">{{ versionLabel }}</dd>
            </div>
            <div class="flex items-center justify-between gap-4 py-2.5 first:pt-0 last:pb-0">
              <dt class="about-row-label">{{ $t('about.license') }}</dt>
              <dd>
                <a
                  :href="licenseUrl"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="text-int-wp-primary-400 hover:text-int-wp-primary-300 text-xs font-medium"
                >
                  {{ $t('about.license_value') }}
                </a>
              </dd>
            </div>
            <div class="flex items-center justify-between gap-4 py-2.5 first:pt-0 last:pb-0">
              <dt class="about-row-label">{{ $t('about.upstream') }}</dt>
              <dd>
                <a
                  :href="woodpeckerUrl"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="text-int-wp-primary-400 hover:text-int-wp-primary-300 text-xs font-medium"
                >
                  {{ $t('about.upstream_value') }}
                </a>
              </dd>
            </div>
          </dl>
        </section>
      </div>

      <section class="about-card">
        <div class="flex items-center gap-2.5">
          <span class="about-icon">
            <Icon name="forge" class="h-4 w-4" />
          </span>
          <h3 class="about-heading">{{ $t('about.links') }}</h3>
        </div>
        <div class="mt-4 grid gap-3 sm:grid-cols-3">
          <a
            v-for="link in links"
            :key="link.label"
            :href="link.href"
            target="_blank"
            rel="noopener noreferrer"
            class="group border-wp-background-400/70 bg-wp-background-100/60 hover:border-int-wp-primary-400/40 hover:bg-wp-control-neutral-100/70 flex items-center gap-3 rounded-xl border p-3.5 transition-colors dark:border-white/10 dark:bg-white/5 dark:hover:bg-white/10"
          >
            <span class="about-icon">
              <Icon :name="link.icon" class="h-4 w-4" />
            </span>
            <span class="min-w-0 flex-1">
              <span class="text-wp-text-100 block truncate text-sm font-medium">{{ link.label }}</span>
              <span class="text-wp-text-alt-100 block truncate text-[11px]">{{ link.hint }}</span>
            </span>
            <Icon
              name="chevron-right"
              class="text-wp-text-alt-100 h-4 w-4 shrink-0 transition-transform group-hover:translate-x-0.5"
            />
          </a>
        </div>
      </section>

      <section
        class="border-wp-background-400/70 bg-wp-background-200/40 rounded-xl border p-4 dark:border-white/10 dark:bg-white/5"
      >
        <h3 class="about-heading">{{ $t('about.credits') }}</h3>
        <p class="text-wp-text-alt-100 mt-2 text-xs leading-relaxed">{{ $t('about.credits_text') }}</p>
      </section>
    </div>
  </Scaffold>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import logoMark from '~/assets/logo-mark.png';
import Icon from '~/components/atomic/Icon.vue';
import type { IconNames } from '~/components/atomic/Icon.vue';
import Scaffold from '~/components/layout/scaffold/Scaffold.vue';
import useConfig from '~/compositions/useConfig';
import { useVersion } from '~/compositions/useVersion';
import { useWPTitle } from '~/compositions/useWPTitle';

const { t } = useI18n();
const config = useConfig();
const version = useVersion();

const brandName = 'LynxCI';
const sourceUrl = 'https://github.com/PorKeat/LynxCI';
const licenseUrl = `${sourceUrl}/blob/main/LICENSE`;
const woodpeckerUrl = 'https://woodpecker-ci.org/';

const versionLabel = computed(() => version.value?.current ?? config.version ?? 'dev');

const links = computed<{ icon: IconNames; label: string; hint: string; href: string }[]>(() => [
  { icon: 'github', label: t('about.source'), hint: t('about.source_desc'), href: sourceUrl },
  { icon: 'question', label: t('docs'), hint: t('about.docs_desc'), href: 'https://lynx-ci.org/' },
  { icon: 'bug-outline', label: t('about.issues'), hint: t('about.issues_desc'), href: `${sourceUrl}/issues` },
]);

useWPTitle(computed(() => [t('about.title')]));
</script>

<style scoped>
@reference '~/tailwind.css';

.about-card {
  @apply border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 rounded-xl border p-5 backdrop-blur dark:border-white/10;
}

.about-heading {
  @apply text-wp-text-100 text-sm font-semibold;
}

.about-icon {
  @apply bg-int-wp-primary-400/10 text-int-wp-primary-400 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg;
}

.about-text {
  @apply text-wp-text-alt-100 mt-3 text-sm leading-relaxed;
}

.about-chip {
  @apply border-wp-background-400/60 bg-wp-background-100/60 text-wp-text-alt-100 rounded-full border px-2.5 py-1 text-[11px] font-medium dark:border-white/10 dark:bg-white/5;
}

.about-row-label {
  @apply text-wp-text-alt-100 text-xs;
}
</style>
