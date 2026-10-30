<template>
  <div class="relative flex min-h-[70vh] items-center justify-center overflow-hidden px-4">
    <div
      class="pointer-events-none absolute inset-0 bg-[radial-gradient(ellipse_at_center,rgba(246,96,8,0.14),transparent_62%)]"
    />
    <div
      class="border-wp-background-400/70 bg-wp-background-200/60 dark:bg-wp-background-200/50 relative flex w-full max-w-lg flex-col items-center gap-4 rounded-2xl border p-10 text-center shadow-2xl backdrop-blur dark:border-white/10"
    >
      <img :src="logoMark" class="h-16 w-16 drop-shadow-[0_8px_24px_rgba(246,96,8,0.4)]" alt="LynxCI" />
      <span
        class="from-int-wp-primary-300 to-int-wp-primary-600 bg-linear-to-br bg-clip-text text-6xl font-black tracking-tighter text-transparent"
      >
        {{ $t('not_found.code') }}
      </span>
      <p class="text-wp-text-100 text-lg font-medium">{{ $t('not_found.not_found') }}</p>
      <Button color="primary" :text="$t('not_found.back_home')" :to="{ name: 'home' }" start-icon="back" />
    </div>
  </div>
</template>

<script lang="ts" setup>
import logoMark from '~/assets/logo-mark.png';
import Button from '~/components/atomic/Button.vue';
</script>
