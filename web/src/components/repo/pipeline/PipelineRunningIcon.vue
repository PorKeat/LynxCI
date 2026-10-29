<template>
  <img :src="icon" class="lynx-ci h-15" alt="" />
</template>

<script lang="ts" setup>
import icon from '~/assets/logo-mark.png';
</script>

<style scoped>
@keyframes bob {
  0%,
  100% {
    transform: translateY(0) rotate(0deg);
  }
  50% {
    transform: translateY(-5%) rotate(-2deg);
  }
}

.lynx-ci {
  animation: bob 1.2s ease-in-out infinite;
}
</style>
