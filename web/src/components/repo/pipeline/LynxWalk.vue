<template>
  <div
    class="pointer-events-none absolute inset-y-0 right-12 left-1/2 hidden overflow-hidden md:block"
    aria-hidden="true"
  >
    <span class="portal left-0" />
    <span class="portal right-0" />
    <span
      class="via-int-wp-primary-400/35 absolute top-1/2 right-2 left-2 h-px -translate-y-1/2 bg-linear-to-r from-transparent to-transparent"
    />
    <span class="lynx-walk absolute top-1/2 left-0 -translate-y-1/2">
      <img :src="icon" class="h-9 w-auto object-contain drop-shadow-[0_2px_10px_rgba(246,96,8,0.55)]" alt="" />
    </span>
  </div>
</template>

<script setup lang="ts">
import icon from '~/assets/lynx-walking.svg?url';
</script>

<style scoped>
.portal {
  position: absolute;
  top: 50%;
  width: 0.375rem;
  height: 2.25rem;
  border-radius: 9999px;
  background: radial-gradient(ellipse, rgba(246, 96, 8, 0.85), rgba(246, 96, 8, 0.2) 45%, transparent 72%);
  box-shadow: 0 0 18px rgba(246, 96, 8, 0.55);
  filter: blur(0.5px);
  transform: translateY(-50%);
  animation: portal-pulse 2.4s ease-in-out infinite;
}

@keyframes portal-pulse {
  0%,
  100% {
    opacity: 0.65;
    transform: translateY(-50%) scaleY(0.9);
  }

  50% {
    opacity: 1;
    transform: translateY(-50%) scaleY(1.08);
  }
}

.lynx-walk {
  animation: portal-walk 6s linear infinite;
}

.lynx-walk img {
  animation: lynx-bob 0.6s ease-in-out infinite alternate;
}

@keyframes portal-walk {
  0% {
    left: -2.5rem;
    opacity: 0;
  }

  12% {
    opacity: 1;
  }

  88% {
    opacity: 1;
  }

  100% {
    left: calc(100% + 2.5rem);
    opacity: 0;
  }
}

@keyframes lynx-bob {
  from {
    transform: translateY(0);
  }

  to {
    transform: translateY(-2px);
  }
}

@media (prefers-reduced-motion: reduce) {
  .portal,
  .lynx-walk,
  .lynx-walk img {
    animation: none;
  }

  .lynx-walk {
    left: 50%;
    opacity: 1;
    transform: translate(-50%, -50%);
  }
}
</style>
