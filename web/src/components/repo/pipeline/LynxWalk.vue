<template>
  <div class="pointer-events-none absolute inset-x-0 bottom-0 h-12 overflow-hidden" aria-hidden="true">
    <div
      class="via-int-wp-primary-400/60 absolute inset-x-4 bottom-2 h-0.5 rounded-full bg-linear-to-r from-transparent to-transparent"
    />
    <img
      :src="icon"
      class="lynx-walk absolute bottom-0 h-12 w-auto object-contain drop-shadow-[0_3px_10px_rgba(246,96,8,0.55)]"
      alt=""
    />
  </div>
</template>

<script setup lang="ts">
import icon from '~/assets/lynx-walking.svg?url';
</script>

<style scoped>
.lynx-walk {
  animation: lynx-walk 7s linear infinite;
  will-change: left, transform;
}

@keyframes lynx-walk {
  0% {
    left: -2.5rem;
    transform: translateY(0) rotate(-3deg);
  }

  12.5% {
    transform: translateY(-2px) rotate(2deg);
  }

  25% {
    transform: translateY(0) rotate(-3deg);
  }

  37.5% {
    transform: translateY(-2px) rotate(2deg);
  }

  50% {
    transform: translateY(0) rotate(-3deg);
  }

  62.5% {
    transform: translateY(-2px) rotate(2deg);
  }

  75% {
    transform: translateY(0) rotate(-3deg);
  }

  87.5% {
    transform: translateY(-2px) rotate(2deg);
  }

  100% {
    left: calc(100% + 2.5rem);
    transform: translateY(0) rotate(-3deg);
  }
}

@media (prefers-reduced-motion: reduce) {
  .lynx-walk {
    left: 50%;
    animation: none;
    transform: translateX(-50%);
  }
}
</style>
