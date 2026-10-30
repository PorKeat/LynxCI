<template>
  <div
    class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 relative overflow-hidden rounded-2xl border p-6 backdrop-blur md:p-8 dark:border-white/10"
  >
    <div
      class="bg-int-wp-primary-400/15 pointer-events-none absolute -top-24 left-1/2 h-56 w-[36rem] -translate-x-1/2 rounded-full blur-3xl"
    />
    <div class="relative flex flex-col gap-6">
      <div class="flex items-start gap-4">
        <span
          class="border-int-wp-primary-400/30 bg-int-wp-primary-400/10 text-int-wp-primary-400 flex h-12 w-12 shrink-0 items-center justify-center rounded-2xl border shadow-[0_0_32px_-8px_rgba(246,96,8,0.65)]"
        >
          <Icon name="agent" class="h-6 w-6" />
        </span>
        <div class="min-w-0">
          <h2 class="text-wp-text-100 text-xl font-semibold tracking-tight">{{ $t('repositories.empty.title') }}</h2>
          <p class="text-wp-text-alt-100 mt-1 max-w-2xl text-sm leading-relaxed">
            {{ $t('repositories.empty.desc') }}
          </p>
        </div>
      </div>

      <ol class="grid gap-3 md:grid-cols-3">
        <li
          v-for="(step, index) in steps"
          :key="step.id"
          class="flex flex-col gap-3 rounded-xl border p-4 transition-colors"
          :class="
            step.done
              ? 'border-wp-state-ok-100/30 bg-wp-state-ok-100/5'
              : 'border-wp-background-400/70 bg-wp-background-100/50 dark:border-white/10 dark:bg-white/5'
          "
        >
          <div class="flex items-center gap-2.5">
            <span
              class="flex h-7 w-7 shrink-0 items-center justify-center rounded-full text-[11px] font-semibold"
              :class="
                step.done
                  ? 'bg-wp-state-ok-100/15 text-wp-state-ok-100'
                  : 'bg-wp-control-neutral-200/70 text-wp-text-alt-100 dark:bg-white/10'
              "
            >
              <Icon v-if="step.done" name="status-success" class="h-4 w-4" />
              <span v-else>{{ index + 1 }}</span>
            </span>
            <span class="text-wp-text-100 text-sm font-semibold">{{ step.title }}</span>
          </div>
          <p class="text-wp-text-alt-100 text-xs leading-relaxed">{{ step.desc }}</p>
          <div class="mt-auto">
            <Button
              v-if="step.id === 'connect' && isAdmin && !step.done"
              color="glass"
              start-icon="forge"
              :text="$t('onboarding.connect_forge')"
              :to="{ name: 'admin-settings-forges' }"
            />
            <Button
              v-else-if="step.id === 'repo'"
              color="primary"
              start-icon="plus"
              :text="$t('onboarding.add_repo')"
              :disabled="!hasForge"
              :to="{ name: 'repo-add' }"
            />
            <span v-else-if="step.id === 'run'" class="text-wp-text-alt-100 text-xs">
              {{ $t('onboarding.waiting') }}
            </span>
          </div>
        </li>
      </ol>

      <p
        v-if="hasForge"
        class="border-wp-control-neutral-300/50 bg-wp-control-neutral-100/50 text-wp-text-alt-100 inline-flex w-fit items-center gap-2 rounded-full border px-3 py-1 text-[11px] dark:border-white/10 dark:bg-white/5"
      >
        <span class="bg-wp-state-ok-100 h-1.5 w-1.5 rounded-full shadow-[0_0_8px_rgba(46,160,67,0.8)]" />
        {{ $t('repositories.empty.connected', { forge: connectedForge }) }}
      </p>
      <p v-else class="text-wp-text-alt-100 text-xs">{{ $t('repositories.empty.hint') }}</p>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import useConfig from '~/compositions/useConfig';
import type { Forge } from '~/lib/api/types';

const props = defineProps<{
  forges: Forge[];
  connectedForge: string;
}>();

const { t } = useI18n();
const { user } = useConfig();

const isAdmin = computed(() => !!user?.admin);
const hasForge = computed(() => props.forges.length > 0);

const steps = computed(() => [
  {
    id: 'connect',
    title: t('onboarding.step_connect'),
    desc: t('onboarding.step_connect_desc'),
    done: hasForge.value,
  },
  {
    id: 'repo',
    title: t('onboarding.step_repo'),
    desc: t('onboarding.step_repo_desc'),
    done: false,
  },
  {
    id: 'run',
    title: t('onboarding.step_run'),
    desc: t('onboarding.step_run_desc'),
    done: false,
  },
]);
</script>
