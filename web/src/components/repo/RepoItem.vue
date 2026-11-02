<template>
  <router-link
    v-if="repo"
    :to="{ name: 'repo', params: { repoId: repo.id } }"
    class="group border-wp-background-400/70 bg-wp-background-200 hover:border-int-wp-primary-400/35 hover:bg-wp-background-300 dark:hover:border-int-wp-primary-400/30 focus-visible:ring-int-wp-primary-400/30 flex cursor-pointer flex-col gap-3 rounded-xl border p-4 transition-colors duration-150 focus-visible:ring-2 focus-visible:outline-none dark:border-white/10"
  >
    <div class="flex min-w-0 items-center gap-3">
      <span
        class="border-wp-background-400/60 bg-wp-background-100 flex h-10 w-10 shrink-0 items-center justify-center overflow-hidden rounded-lg border dark:border-white/10 dark:bg-white/5"
      >
        <img
          v-if="repo.avatar_url && !avatarFailed"
          :src="repo.avatar_url"
          alt=""
          class="h-full w-full object-cover"
          loading="lazy"
          @error="avatarFailed = true"
        />
        <Icon v-else name="repo" class="text-wp-text-alt-100 h-5 w-5" />
      </span>

      <div class="min-w-0 flex-1">
        <div class="flex min-w-0 items-center gap-1.5">
          <span class="text-wp-text-alt-100 truncate text-xs font-medium">{{ ownerLabel }}</span>
          <span class="text-wp-text-100 truncate text-base font-semibold">{{ repo.name }}</span>
          <Icon
            v-if="repo.visibility === RepoVisibility.Private"
            name="visibility-private"
            class="text-wp-text-alt-100 h-4 w-4 shrink-0"
            :title="`${$t('repo.visibility.visibility')}: ${$t('repo.visibility.private.private')}`"
          />
          <Icon
            v-else-if="repo.visibility === RepoVisibility.Internal"
            name="visibility-internal"
            class="text-wp-text-alt-100 h-4 w-4 shrink-0"
            :title="`${$t('repo.visibility.visibility')}: ${$t('repo.visibility.internal.internal')}`"
          />
        </div>
        <div class="text-wp-text-alt-100 mt-0.5 flex items-center gap-1 text-xs">
          <Icon name="branch" class="h-3.5 w-3.5" />
          <span class="truncate">{{ repo.default_branch }}</span>
        </div>
      </div>

      <Icon
        name="chevron-right"
        class="text-wp-text-alt-100 group-hover:text-wp-text-100 h-5 w-5 shrink-0 transition-colors duration-150"
      />
    </div>

    <div class="border-wp-background-400/60 flex min-w-0 items-center gap-2 border-t pt-3 text-xs dark:border-white/5">
      <template v-if="lastPipeline">
        <span
          class="bg-wp-background-100 flex h-7 w-7 shrink-0 items-center justify-center rounded-full dark:bg-white/5"
        >
          <PipelineStatusIcon :status="lastPipeline.status" />
        </span>
        <RenderMarkdown
          class="text-wp-text-100 min-w-0 flex-1 overflow-hidden text-ellipsis whitespace-nowrap"
          :title="message"
          :content="shortMessage"
          inline
        />
        <span class="text-wp-text-alt-100 inline-flex shrink-0 items-center gap-1">
          <Icon name="since" class="h-3.5 w-3.5" />
          {{ since }}
        </span>
      </template>
      <span v-else class="text-wp-text-alt-100">{{ $t('repo.pipeline.no_pipelines') }}</span>
    </div>
  </router-link>
</template>

<script lang="ts" setup>
import { computed, ref } from 'vue';

import Icon from '~/components/atomic/Icon.vue';
import RenderMarkdown from '~/components/atomic/RenderMarkdown.vue';
import PipelineStatusIcon from '~/components/repo/pipeline/PipelineStatusIcon.vue';
import usePipeline from '~/compositions/usePipeline';
import type { Repo } from '~/lib/api/types';
import { RepoVisibility } from '~/lib/api/types';

const props = defineProps<{
  repo: Repo;
}>();

const lastPipeline = computed(() => props.repo.last_pipeline);
const ownerLabel = computed(() => `${props.repo.owner} /`);
const avatarFailed = ref(false);
const { since, shortMessage, message } = usePipeline(lastPipeline);
</script>
