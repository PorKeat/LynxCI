<template>
  <div class="text-wp-text-100 space-y-2">
    <ListItem v-for="agent in agents" :key="agent.id" class="gap-3">
      <span
        class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
      >
        <Icon name="agent" class="h-4 w-4" />
      </span>

      <div class="min-w-0 flex-1">
        <div class="text-wp-text-100 truncate text-sm font-medium">{{ agent.name || `Agent ${agent.id}` }}</div>
        <div class="mt-1.5 flex flex-wrap gap-1">
          <Badge v-if="agent.no_schedule" :value="$t('disabled')" />
          <Badge
            v-if="isAdmin === true && agent.org_id !== -1"
            :label="$t('admin.settings.agents.org.badge')"
            :value="agent.org_id"
          />
          <Badge v-if="agent.platform" :label="$t('admin.settings.agents.platform.badge')" :value="agent.platform" />
          <Badge v-if="agent.backend" :label="$t('admin.settings.agents.backend.badge')" :value="agent.backend" />
          <Badge v-if="agent.capacity" :label="$t('admin.settings.agents.capacity.badge')" :value="agent.capacity" />
          <Badge
            :label="$t('admin.settings.agents.last_contact.badge')"
            :value="agent.last_contact ? date.timeAgo(agent.last_contact * 1000) : $t('admin.settings.agents.never')"
          />
        </div>
      </div>

      <div class="ml-auto flex shrink-0 items-center gap-1">
        <IconButton icon="edit" :title="$t('admin.settings.agents.edit_agent')" @click="$emit('edit', agent)" />
        <IconButton
          icon="trash"
          class="hover:text-wp-error-100"
          :title="$t('admin.settings.agents.delete_agent')"
          :is-loading="isDeleting"
          @click="$emit('delete', agent)"
        />
      </div>
    </ListItem>

    <div v-if="loading" class="flex justify-center py-6">
      <Icon name="spinner" class="text-wp-text-alt-100 animate-spin" />
    </div>
    <div
      v-else-if="agents?.length === 0"
      class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 flex flex-col items-center gap-2 rounded-xl border p-8 text-center dark:border-white/10"
    >
      <span
        class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-10 w-10 items-center justify-center rounded-xl border dark:border-white/10 dark:bg-white/5"
      >
        <Icon name="agent" class="h-5 w-5" />
      </span>
      <p class="text-wp-text-alt-100 text-sm">{{ $t('admin.settings.agents.none') }}</p>
    </div>
  </div>
</template>

<script lang="ts" setup>
import Badge from '~/components/atomic/Badge.vue';
import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import ListItem from '~/components/atomic/ListItem.vue';
import { useDate } from '~/compositions/useDate';
import type { Agent } from '~/lib/api/types';

defineProps<{
  agents: Agent[];
  isDeleting: boolean;
  loading: boolean;
  isAdmin?: boolean;
}>();

defineEmits<{
  (e: 'edit', agent: Agent): void;
  (e: 'delete', agent: Agent): void;
}>();

const date = useDate();
</script>
