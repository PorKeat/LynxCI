<template>
  <Settings :title="$t('repo.settings.actions.actions')" :description="$t('repo.settings.actions.desc')">
    <div class="flex flex-col gap-6">
      <section class="flex flex-col gap-3">
        <div class="flex items-center gap-2">
          <span class="bg-int-wp-primary-400 h-1 w-6 rounded-full" />
          <h2 class="text-wp-text-alt-100 text-[11px] font-semibold tracking-wider uppercase">
            {{ $t('repo.settings.actions.maintenance') }}
          </h2>
        </div>

        <div class="grid gap-3 md:grid-cols-2">
          <div
            class="group border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 hover:border-wp-state-info-100/30 relative overflow-hidden rounded-xl border p-4 backdrop-blur transition-all duration-200 hover:-translate-y-0.5 hover:shadow-[0_18px_40px_-28px_rgba(8,145,178,0.8)] dark:border-white/10"
          >
            <div
              class="bg-wp-state-info-100/10 pointer-events-none absolute -top-10 -right-10 h-28 w-28 rounded-full blur-2xl"
            />
            <div class="relative flex items-start gap-3">
              <span
                class="bg-wp-state-info-100/10 text-wp-state-info-100 ring-wp-state-info-100/20 flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ring-1"
              >
                <Icon name="heal" class="h-5 w-5" />
              </span>
              <div class="min-w-0 flex-1">
                <h3 class="text-wp-text-100 text-sm font-semibold">
                  {{ $t('repo.settings.actions.repair.repair') }}
                </h3>
                <p class="text-wp-text-alt-100 mt-1 text-xs leading-relaxed">
                  {{ $t('repo.settings.actions.repair.desc') }}
                </p>
              </div>
            </div>
            <Button
              class="mt-4 w-full"
              color="glass"
              start-icon="heal"
              :is-loading="isRepairingRepo"
              :text="$t('repo.settings.actions.repair.repair')"
              @click="repairRepo"
            />
          </div>

          <div
            class="group border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 hover:border-wp-state-warn-100/30 relative overflow-hidden rounded-xl border p-4 backdrop-blur transition-all duration-200 hover:-translate-y-0.5 hover:shadow-[0_18px_40px_-28px_rgba(250,204,21,0.5)] dark:border-white/10"
          >
            <div
              class="bg-wp-state-warn-100/10 pointer-events-none absolute -top-10 -right-10 h-28 w-28 rounded-full blur-2xl"
            />
            <div class="relative flex items-start gap-3">
              <span
                class="bg-wp-state-warn-100/10 text-wp-state-warn-100 ring-wp-state-warn-100/20 flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ring-1"
              >
                <Icon name="turn-off" class="h-5 w-5" />
              </span>
              <div class="min-w-0 flex-1">
                <div class="flex flex-wrap items-center gap-2">
                  <h3 class="text-wp-text-100 text-sm font-semibold">
                    {{
                      isActive ? $t('repo.settings.actions.disable.disable') : $t('repo.settings.actions.enable.enable')
                    }}
                  </h3>
                  <span
                    class="inline-flex items-center gap-1.5 rounded-full border px-2 py-0.5 text-[10px] font-medium"
                    :class="
                      isActive
                        ? 'border-wp-state-ok-100/30 bg-wp-state-ok-100/10 text-wp-state-ok-100'
                        : 'border-wp-background-400/60 bg-wp-control-neutral-100/60 text-wp-text-alt-100 dark:border-white/10 dark:bg-white/5'
                    "
                  >
                    <span
                      class="h-1.5 w-1.5 rounded-full"
                      :class="isActive ? 'bg-wp-state-ok-100' : 'bg-wp-state-neutral-100'"
                    />
                    {{ isActive ? $t('repo.settings.actions.active') : $t('repo.settings.actions.inactive') }}
                  </span>
                </div>
                <p class="text-wp-text-alt-100 mt-1 text-xs leading-relaxed">
                  {{ isActive ? $t('repo.settings.actions.disable.desc') : $t('repo.settings.actions.enable.desc') }}
                </p>
              </div>
            </div>
            <Button
              v-if="isActive"
              class="mt-4 w-full"
              color="glass"
              start-icon="turn-off"
              :is-loading="isDeactivatingRepo"
              :text="$t('repo.settings.actions.disable.disable')"
              @click="deactivateRepo"
            />
            <Button
              v-else
              class="mt-4 w-full"
              color="primary"
              start-icon="turn-off"
              :is-loading="isActivatingRepo"
              :text="$t('repo.settings.actions.enable.enable')"
              @click="activateRepo"
            />
          </div>
        </div>
      </section>

      <section class="flex flex-col gap-3">
        <div class="flex items-center gap-2">
          <span class="bg-wp-error-100 h-1 w-6 rounded-full" />
          <h2 class="text-wp-text-alt-100 text-[11px] font-semibold tracking-wider uppercase">
            {{ $t('repo.settings.actions.danger_zone') }}
          </h2>
        </div>

        <div class="border-wp-error-100/20 bg-wp-error-100/5 relative overflow-hidden rounded-xl border p-4">
          <div
            class="bg-wp-error-100/10 pointer-events-none absolute -top-16 -right-16 h-48 w-48 rounded-full blur-3xl"
          />
          <div class="relative flex flex-col gap-4 sm:flex-row sm:items-center">
            <span
              class="bg-wp-error-100/10 text-wp-error-100 ring-wp-error-100/20 flex h-10 w-10 shrink-0 items-center justify-center rounded-xl ring-1"
            >
              <Icon name="trash" class="h-5 w-5" />
            </span>
            <div class="min-w-0 flex-1">
              <h3 class="text-wp-text-100 text-sm font-semibold">{{ $t('repo.settings.actions.delete.delete') }}</h3>
              <p class="text-wp-text-alt-100 mt-1 text-xs leading-relaxed">
                {{ $t('repo.settings.actions.delete.desc') }}
              </p>
            </div>
            <Button
              class="shrink-0"
              color="red"
              start-icon="trash"
              :is-loading="isDeletingRepo"
              :text="$t('repo.settings.actions.delete.delete')"
              @click="deleteRepo"
            />
          </div>
        </div>
      </section>
    </div>
  </Settings>
</template>

<script lang="ts" setup>
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import Settings from '~/components/layout/Settings.vue';
import useApiClient from '~/compositions/useApiClient';
import { useAsyncAction } from '~/compositions/useAsyncAction';
import { requiredInject } from '~/compositions/useInjectProvide';
import useNotifications from '~/compositions/useNotifications';
import { useWPTitle } from '~/compositions/useWPTitle';

const apiClient = useApiClient();
const router = useRouter();
const notifications = useNotifications();
const i18n = useI18n();

const repo = requiredInject('repo');

const { doSubmit: repairRepo, isLoading: isRepairingRepo } = useAsyncAction(async () => {
  await apiClient.repairRepo(repo.value.id);
  notifications.notify({ title: i18n.t('repo.settings.actions.repair.success'), type: 'success' });
});

const { doSubmit: deleteRepo, isLoading: isDeletingRepo } = useAsyncAction(async () => {
  // TODO: use proper dialog
  // eslint-disable-next-line no-alert
  if (!confirm(i18n.t('repo.settings.actions.delete.confirm'))) {
    return;
  }

  await apiClient.deleteRepo(repo.value.id);
  notifications.notify({ title: i18n.t('repo.settings.actions.delete.success'), type: 'success' });
  await router.replace({ name: 'repos' });
});

const { doSubmit: activateRepo, isLoading: isActivatingRepo } = useAsyncAction(async () => {
  await apiClient.activateRepo(repo.value.forge_remote_id);
  notifications.notify({ title: i18n.t('repo.settings.actions.enable.success'), type: 'success' });
});

const { doSubmit: deactivateRepo, isLoading: isDeactivatingRepo } = useAsyncAction(async () => {
  await apiClient.deleteRepo(repo.value.id, false);
  notifications.notify({ title: i18n.t('repo.settings.actions.disable.success'), type: 'success' });
  await router.replace({ name: 'repos' });
});

const isActive = computed(() => repo?.value.active);

useWPTitle(computed(() => [i18n.t('repo.settings.actions.actions'), repo.value.full_name]));
</script>
