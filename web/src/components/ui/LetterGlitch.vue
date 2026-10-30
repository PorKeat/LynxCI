<!--
  Adapted from Vue Bits' Letter Glitch (MIT + Commons Clause).
  Source: https://vue-bits.dev/components/letter-glitch
  Adapted for LynxCI: brand colors, transparent full-bleed layout, reliable
  color interpolation, reduced-motion support, and a class prop.
-->
<template>
  <div :class="cn('absolute inset-0 overflow-hidden', props.class)" aria-hidden="true">
    <canvas ref="canvasRef" class="absolute inset-0 h-full w-full" />
    <div
      v-if="outerVignette"
      class="pointer-events-none absolute inset-0 bg-[radial-gradient(circle,rgba(0,0,0,0)_60%,rgba(0,0,0,1)_100%)]"
    />
    <div
      v-if="centerVignette"
      class="pointer-events-none absolute inset-0 bg-[radial-gradient(circle,rgba(0,0,0,0.8)_0%,rgba(0,0,0,0)_60%)]"
    />
  </div>
</template>

<script setup lang="ts">
import { onMounted, onUnmounted, useTemplateRef, watch } from 'vue';

import { cn } from '~/lib/utils';

interface RGB {
  r: number;
  g: number;
  b: number;
}

interface Letter {
  char: string;
  color: RGB;
  startColor: RGB;
  targetColor: RGB;
  colorProgress: number;
}

interface Props {
  glitchColors?: string[];
  glitchSpeed?: number;
  centerVignette?: boolean;
  outerVignette?: boolean;
  smooth?: boolean;
  class?: string;
}

const props = withDefaults(defineProps<Props>(), {
  glitchColors: () => ['#f66008', '#ff8a3d', '#ffb27a', '#6b5a4e'],
  glitchSpeed: 50,
  centerVignette: false,
  outerVignette: false,
  smooth: true,
  class: '',
});

const canvasRef = useTemplateRef<HTMLCanvasElement>('canvasRef');
const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

let ctx: CanvasRenderingContext2D | null = null;
let animationId: number | null = null;
let letters: Letter[] = [];
let columns = 0;
let rows = 0;
let viewWidth = 0;
let viewHeight = 0;
let lastGlitch = 0;
let resizeTimer: ReturnType<typeof setTimeout> | undefined;

const fontSize = 16;
const charWidth = 10;
const charHeight = 20;
const lettersAndSymbols = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ!@#$&*()-_+=/[]{ };:<>.,0123456789'.split('');

function hexToRgb(hex: string): RGB | null {
  const value = hex.replace('#', '');
  const full =
    value.length === 3
      ? value
          .split('')
          .map((c) => c + c)
          .join('')
      : value;
  if (!/^[0-9a-f]{6}$/i.test(full)) return null;
  return {
    r: Number.parseInt(full.slice(0, 2), 16),
    g: Number.parseInt(full.slice(2, 4), 16),
    b: Number.parseInt(full.slice(4, 6), 16),
  };
}

function getRandomChar(): string {
  return lettersAndSymbols[Math.floor(Math.random() * lettersAndSymbols.length)];
}

function getRandomColor(): RGB {
  const parsed = hexToRgb(props.glitchColors[Math.floor(Math.random() * props.glitchColors.length)]);
  return parsed ?? { r: 246, g: 96, b: 8 };
}

function rgbString({ r, g, b }: RGB): string {
  return `rgb(${r}, ${g}, ${b})`;
}

function lerpColor(start: RGB, end: RGB, factor: number): RGB {
  return {
    r: Math.round(start.r + (end.r - start.r) * factor),
    g: Math.round(start.g + (end.g - start.g) * factor),
    b: Math.round(start.b + (end.b - start.b) * factor),
  };
}

function calculateGrid(width: number, height: number) {
  return {
    columns: Math.ceil(width / charWidth),
    rows: Math.ceil(height / charHeight),
  };
}

function initializeLetters() {
  letters = Array.from({ length: columns * rows }, () => {
    const color = getRandomColor();
    return {
      char: getRandomChar(),
      color,
      startColor: { ...color },
      targetColor: getRandomColor(),
      colorProgress: 1,
    };
  });
}

function drawLetters() {
  const context = ctx;
  if (!context) return;
  context.clearRect(0, 0, viewWidth, viewHeight);
  context.font = `${fontSize}px monospace`;
  context.textBaseline = 'top';

  letters.forEach((letter, index) => {
    const x = (index % columns) * charWidth;
    const y = Math.floor(index / columns) * charHeight;
    context.fillStyle = rgbString(letter.color);
    context.fillText(letter.char, x, y);
  });
}

function updateLetters() {
  if (letters.length === 0) return;
  const updateCount = Math.max(1, Math.floor(letters.length * 0.05));

  for (let i = 0; i < updateCount; i += 1) {
    const letter = letters[Math.floor(Math.random() * letters.length)];
    if (!letter) continue;

    letter.char = getRandomChar();
    letter.startColor = { ...letter.color };
    letter.targetColor = getRandomColor();

    if (props.smooth) {
      letter.colorProgress = 0;
    } else {
      letter.color = { ...letter.targetColor };
      letter.colorProgress = 1;
    }
  }
}

function handleSmoothTransitions() {
  let needsRedraw = false;
  letters.forEach((letter) => {
    if (letter.colorProgress < 1) {
      letter.colorProgress = Math.min(1, letter.colorProgress + 0.06);
      letter.color = lerpColor(letter.startColor, letter.targetColor, letter.colorProgress);
      needsRedraw = true;
    }
  });

  if (needsRedraw) drawLetters();
}

function animate() {
  if (reduceMotion) return;

  const now = Date.now();
  if (now - lastGlitch >= props.glitchSpeed) {
    updateLetters();
    drawLetters();
    lastGlitch = now;
  }

  if (props.smooth) handleSmoothTransitions();
  animationId = requestAnimationFrame(animate);
}

function resizeCanvas() {
  const canvas = canvasRef.value;
  const parent = canvas?.parentElement;
  if (!canvas || !parent) return;

  const rect = parent.getBoundingClientRect();
  const dpr = Math.min(window.devicePixelRatio || 1, 1.5);
  viewWidth = Math.max(rect.width, 300);
  viewHeight = Math.max(rect.height, 300);

  canvas.width = viewWidth * dpr;
  canvas.height = viewHeight * dpr;
  canvas.style.width = `${viewWidth}px`;
  canvas.style.height = `${viewHeight}px`;

  ctx?.setTransform(dpr, 0, 0, dpr, 0, 0);
  ({ columns, rows } = calculateGrid(viewWidth, viewHeight));
  initializeLetters();
  drawLetters();
}

function stopAnimation() {
  if (animationId !== null) {
    cancelAnimationFrame(animationId);
    animationId = null;
  }
}

function startAnimation() {
  stopAnimation();
  if (reduceMotion) return;
  lastGlitch = Date.now();
  animate();
}

function handleResize() {
  clearTimeout(resizeTimer);
  resizeTimer = setTimeout(() => {
    stopAnimation();
    resizeCanvas();
    startAnimation();
  }, 120);
}

function handleVisibility() {
  if (document.hidden) {
    stopAnimation();
  } else {
    startAnimation();
  }
}

onMounted(() => {
  const canvas = canvasRef.value;
  if (!canvas) return;

  ctx = canvas.getContext('2d');
  resizeCanvas();
  startAnimation();
  window.addEventListener('resize', handleResize);
  document.addEventListener('visibilitychange', handleVisibility);
});

onUnmounted(() => {
  stopAnimation();
  clearTimeout(resizeTimer);
  window.removeEventListener('resize', handleResize);
  document.removeEventListener('visibilitychange', handleVisibility);
});

watch(
  () => [props.glitchSpeed, props.smooth],
  () => startAnimation(),
);
</script>
