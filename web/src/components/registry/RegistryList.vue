<template>
  <div class="text-wp-text-100 space-y-3">
    <DataTable v-if="registries.length > 0" :columns="columns">
      <div v-for="registry in registries" :key="registry.id" class="wp-table-row">
        <div class="flex min-w-0 items-center gap-2.5">
          <span
            class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
          >
            <Icon name="docker" class="h-4 w-4" />
          </span>
          <span class="text-wp-text-100 truncate text-sm font-medium">{{ registry.address }}</span>
        </div>

        <div>
          <Badge :value="scopeLabel(registry)" />
        </div>

        <div class="flex items-center justify-end gap-1">
          <template v-if="registry.edit !== false">
            <IconButton
              :icon="registry.readonly ? 'chevron-right' : 'edit'"
              :title="registry.readonly ? $t('registries.view') : $t('registries.edit')"
              @click="editRegistry(registry)"
            />
            <IconButton
              v-if="!registry.readonly"
              icon="trash"
              class="hover:text-wp-error-100"
              :is-loading="isDeleting"
              :title="$t('registries.delete')"
              @click="deleteRegistry(registry)"
            />
          </template>
        </div>
      </div>
    </DataTable>

    <div v-if="loading" class="flex justify-center py-6">
      <Icon name="spinner" class="text-wp-text-alt-100 animate-spin" />
    </div>
    <div
      v-else-if="registries?.length === 0"
      class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 flex flex-col items-center gap-2 rounded-xl border p-8 text-center dark:border-white/10"
    >
      <span
        class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-10 w-10 items-center justify-center rounded-xl border dark:border-white/10 dark:bg-white/5"
      >
        <Icon name="docker" class="h-5 w-5" />
      </span>
      <p class="text-wp-text-alt-100 text-sm">{{ $t('registries.none') }}</p>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { computed, toRef } from 'vue';
import { useI18n } from 'vue-i18n';

import Badge from '~/components/atomic/Badge.vue';
import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import DataTable from '~/components/layout/DataTable.vue';
import type { TableColumn } from '~/components/layout/DataTable.vue';
import type { Registry } from '~/lib/api/types';

const props = defineProps<{
  modelValue: (Registry & { edit?: boolean })[];
  isDeleting: boolean;
  loading: boolean;
}>();

const emit = defineEmits<{
  (event: 'edit', registry: Registry): void;
  (event: 'delete', registry: Registry): void;
}>();

const i18n = useI18n();

const registries = toRef(props, 'modelValue');

const columns = computed<TableColumn[]>(() => [
  { key: 'address', label: i18n.t('registries.address.address') },
  { key: 'scope', label: i18n.t('table.scope'), width: '8rem' },
  { key: 'actions', label: i18n.t('table.actions'), width: '5.5rem', align: 'right' },
]);

function scopeLabel(registry: Registry) {
  if (registry.org_id === 0 && registry.repo_id === 0) {
    return i18n.t('global_level_registry');
  }
  if (registry.repo_id === 0) {
    return i18n.t('org_level_registry');
  }
  return i18n.t('table.repository');
}

function editRegistry(registry: Registry) {
  emit('edit', registry);
}

function deleteRegistry(registry: Registry) {
  // TODO: use proper dialog
  // eslint-disable-next-line no-alert
  if (!confirm(i18n.t('registries.delete_confirm'))) {
    return;
  }
  emit('delete', registry);
}
</script>
