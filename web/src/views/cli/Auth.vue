<template>
  <div class="relative flex min-h-[80vh] items-center justify-center overflow-hidden px-4 py-10">
    <div
      class="pointer-events-none absolute inset-0 bg-[radial-gradient(circle_at_30%_10%,rgba(246,96,8,0.16),transparent_55%),radial-gradient(circle_at_80%_90%,rgba(255,138,61,0.12),transparent_55%)]"
    />
    <div
      class="border-wp-background-400/70 bg-wp-background-200/70 dark:bg-wp-background-200/50 relative w-full max-w-md rounded-2xl border p-8 text-center shadow-2xl backdrop-blur dark:border-white/10"
    >
      <img :src="logo" class="mx-auto mb-6 w-24 drop-shadow-[0_16px_40px_rgba(246,96,8,0.35)]" alt="LynxCI" />
      <template v-if="state === 'confirm'">
        <h1 class="text-wp-text-100 text-2xl font-semibold tracking-tight">{{ $t('login_to_cli') }}</h1>
        <p class="text-wp-text-alt-100 mt-2 text-sm leading-relaxed">{{ $t('login_to_cli_description') }}</p>
      </template>
      <template v-else-if="state === 'success'">
        <h1 class="text-wp-text-100 text-2xl font-semibold tracking-tight">{{ $t('cli_login_success') }}</h1>
        <p class="text-wp-text-alt-100 mt-2 text-sm">{{ $t('return_to_cli') }}</p>
      </template>
      <template v-else-if="state === 'failed'">
        <h1 class="text-wp-error-100 text-2xl font-semibold tracking-tight">{{ $t('cli_login_failed') }}</h1>
        <p class="text-wp-text-alt-100 mt-2 text-sm">{{ $t('return_to_cli') }}</p>
      </template>
      <template v-else-if="state === 'denied'">
        <h1 class="text-wp-text-100 text-2xl font-semibold tracking-tight">{{ $t('cli_login_denied') }}</h1>
        <p class="text-wp-text-alt-100 mt-2 text-sm">{{ $t('return_to_cli') }}</p>
      </template>

      <div v-if="state === 'confirm'" class="mt-6 flex justify-center gap-3">
        <Button :text="$t('login_to_cli')" color="primary" @click="sendToken(false)" />
        <Button :text="$t('abort')" color="red" @click="abortLogin" />
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';

import logo from '~/assets/logo.png';
import Button from '~/components/atomic/Button.vue';
import useApiClient from '~/compositions/useApiClient';

const apiClient = useApiClient();
const route = useRoute();
const { t } = useI18n();
const state = ref<'confirm' | 'success' | 'failed' | 'denied'>('confirm');

async function sendToken(abort = false) {
  const port = route.query.port as string;
  if (!port) {
    throw new Error('Unexpected: port not found');
  }

  const address = `http://localhost:${port}`;

  const token = abort ? '' : await apiClient.getToken();

  const resp = await fetch(`${address}/token`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ token }),
  });

  if (abort) {
    state.value = 'denied';
    window.close();
    return;
  }

  const data = (await resp.json()) as { ok: string };
  if (data.ok === 'true') {
    state.value = 'success';
  } else {
    state.value = 'failed';
    // eslint-disable-next-line no-alert
    alert(t('cli_login_failed'));
  }
}

async function abortLogin() {
  await sendToken(true);
}
</script>
