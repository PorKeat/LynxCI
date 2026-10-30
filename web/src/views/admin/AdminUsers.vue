<template>
  <Settings :title="$t('admin.settings.users.users')" :description="$t('admin.settings.users.desc')">
    <template #headerActions>
      <Button
        v-if="selectedUser"
        :text="$t('admin.settings.users.show')"
        start-icon="back"
        @click="selectedUser = undefined"
      />
      <Button v-else :text="$t('admin.settings.users.add')" start-icon="plus" @click="showAddUser" />
    </template>

    <div v-if="!selectedUser" class="text-wp-text-100 space-y-3">
      <DataTable v-if="users && users.length > 0" :columns="columns">
        <div v-for="user in users" :key="user.id" class="wp-table-row">
          <div class="flex min-w-0 items-center gap-2.5">
            <img
              v-if="user.avatar_url"
              class="border-wp-background-400/50 h-8 w-8 shrink-0 rounded-lg border object-cover dark:border-white/10"
              :src="user.avatar_url"
              alt=""
            />
            <span
              v-else
              class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg border dark:border-white/10 dark:bg-white/5"
            >
              <Icon name="user" class="h-4 w-4" />
            </span>

            <div class="min-w-0">
              <span class="text-wp-text-100 block truncate text-sm font-medium">{{ user.login }}</span>
              <div class="mt-1 flex flex-wrap gap-1">
                <Badge
                  v-if="user.admin_revoked"
                  :value="$t('admin.settings.users.admin.admin_revoked')"
                  :title="$t('admin.settings.users.admin.admin_revoked_desc')"
                />
                <Badge
                  v-else-if="user.admin_env"
                  :value="$t('admin.settings.users.admin.admin_env')"
                  :title="$t('admin.settings.users.admin.admin_env_desc')"
                />
                <Badge v-else-if="user.admin" :value="$t('admin.settings.users.admin.admin')" />
              </div>
            </div>
          </div>

          <div>
            <Badge v-if="forgesMap.has(user.forge_id)" :value="forgesMap.get(user.forge_id)" />
          </div>

          <div class="flex items-center justify-end gap-1">
            <IconButton icon="edit" :title="$t('admin.settings.users.edit_user')" @click="editUser(user)" />
            <IconButton
              icon="trash"
              :title="$t('admin.settings.users.delete_user')"
              class="hover:text-wp-error-100"
              :is-loading="isDeleting"
              @click="deleteUser(user)"
            />
          </div>
        </div>
      </DataTable>

      <div v-if="loading" class="flex justify-center py-6">
        <Icon name="spinner" class="text-wp-text-alt-100 animate-spin" />
      </div>
      <div
        v-else-if="users?.length === 0"
        class="border-wp-background-400/70 bg-wp-background-200/50 dark:bg-wp-background-200/40 flex flex-col items-center gap-2 rounded-xl border p-8 text-center dark:border-white/10"
      >
        <span
          class="border-wp-background-400/50 bg-wp-background-100/60 text-wp-text-alt-100 flex h-10 w-10 items-center justify-center rounded-xl border dark:border-white/10 dark:bg-white/5"
        >
          <Icon name="user" class="h-5 w-5" />
        </span>
        <p class="text-wp-text-alt-100 text-sm">{{ $t('admin.settings.users.none') }}</p>
      </div>
    </div>
    <div v-else>
      <form class="max-w-2xl" @submit.prevent="saveUser">
        <InputField v-slot="{ id }" :label="$t('admin.settings.users.login')">
          <TextField
            :id="id"
            v-model="selectedUser.login"
            :placeholder="$t('admin.settings.users.login')"
            :disabled="isEditingUser"
          />
        </InputField>

        <InputField
          v-if="isEditingUser && selectedUser!.forge_id !== undefined && forgesMap.has(selectedUser!.forge_id)"
          v-slot="{ id }"
          :label="$t('admin.settings.users.forge')"
        >
          <TextField :id="id" v-model="selectedUserForge" :placeholder="$t('admin.settings.users.forge')" disabled />
        </InputField>

        <InputField v-else-if="!isEditingUser" v-slot="{ id }" :label="$t('admin.settings.users.forge')">
          <SelectField :id="id" v-model="selectedForgeId" :options="forgeOptions" />
        </InputField>

        <InputField v-slot="{ id }" :label="$t('admin.settings.users.email')">
          <TextField :id="id" v-model="selectedUser.email" :placeholder="$t('admin.settings.users.email')" />
        </InputField>

        <InputField v-slot="{ id }" :label="$t('admin.settings.users.avatar_url')">
          <div class="flex gap-2">
            <img v-if="selectedUser.avatar_url" class="h-8 w-8 rounded-md" :src="selectedUser.avatar_url" />
            <TextField
              :id="id"
              v-model="selectedUser.avatar_url"
              login
              :placeholder="$t('admin.settings.users.avatar_url')"
            />
          </div>
        </InputField>

        <InputField :label="$t('admin.settings.users.admin.admin')">
          <Warning
            v-if="selectedUser.admin_env"
            class="mb-4 text-sm"
            :text="$t('admin.settings.users.admin.admin_warning')"
          />

          <Checkbox
            :model-value="selectedUser.admin || false"
            :label="$t('admin.settings.users.admin.placeholder')"
            @update:model-value="selectedUser!.admin = $event"
          />
        </InputField>

        <div class="flex gap-2">
          <Button :text="$t('admin.settings.users.cancel')" @click="selectedUser = undefined" />

          <Button
            :is-loading="isSaving"
            type="submit"
            color="primary"
            :text="isEditingUser ? $t('admin.settings.users.save') : $t('admin.settings.users.add')"
          />
        </div>
      </form>
    </div>
  </Settings>
</template>

<script lang="ts" setup>
import { computed, onMounted, ref } from 'vue';
import { useI18n } from 'vue-i18n';

import Badge from '~/components/atomic/Badge.vue';
import Button from '~/components/atomic/Button.vue';
import Icon from '~/components/atomic/Icon.vue';
import IconButton from '~/components/atomic/IconButton.vue';
import DataTable from '~/components/layout/DataTable.vue';
import type { TableColumn } from '~/components/layout/DataTable.vue';
import Warning from '~/components/atomic/Warning.vue';
import Checkbox from '~/components/form/Checkbox.vue';
import InputField from '~/components/form/InputField.vue';
import SelectField from '~/components/form/SelectField.vue';
import TextField from '~/components/form/TextField.vue';
import Settings from '~/components/layout/Settings.vue';
import useApiClient from '~/compositions/useApiClient';
import { useAsyncAction } from '~/compositions/useAsyncAction';
import useNotifications from '~/compositions/useNotifications';
import { usePagination } from '~/compositions/usePaginate';
import { useWPTitle } from '~/compositions/useWPTitle';
import { DEFAULT_FORGE_ID } from '~/lib/api';
import type { User } from '~/lib/api/types';
import { deepClone } from '~/lib/utils';

const apiClient = useApiClient();
const notifications = useNotifications();
const { t } = useI18n();

const forgesMap = ref<Map<number, string>>(new Map());

const columns = computed<TableColumn[]>(() => [
  { key: 'user', label: t('table.user') },
  { key: 'forge', label: t('admin.settings.users.forge'), width: '10rem' },
  { key: 'actions', label: t('table.actions'), width: '5.5rem', align: 'right' },
]);

const selectedUser = ref<Partial<User>>();
const isEditingUser = computed(() => !!selectedUser.value?.id);
const selectedUserForge = computed(() => forgesMap.value.get(selectedUser.value?.forge_id || -1));
const forgeOptions = computed(() => Array.from(forgesMap.value, ([id, name]) => ({ value: String(id), text: name })));
const selectedForgeId = computed({
  get: () => String(selectedUser.value?.forge_id ?? DEFAULT_FORGE_ID),
  set: (value) => {
    if (selectedUser.value) {
      selectedUser.value.forge_id = Number(value);
    }
  },
});

async function loadForges() {
  const forges = await apiClient.getForges({ page: 1 });
  if (forges) {
    forgesMap.value = new Map(
      forges.map((forge) => {
        let name = forge.type.charAt(0).toUpperCase() + forge.type.slice(1);

        if (forge.url || forge.oauth_host) {
          const url = new URL(forge.oauth_host || forge.url);
          name = url.hostname;
        }

        return [forge.id, name];
      }),
    );
  }
}

onMounted(loadForges);

async function loadUsers(page: number): Promise<User[] | null> {
  return apiClient.getUsers({ page });
}

const { resetPage, data: users, loading } = usePagination(loadUsers, () => !selectedUser.value);

const { doSubmit: saveUser, isLoading: isSaving } = useAsyncAction(async () => {
  if (!selectedUser.value) {
    throw new Error("Unexpected: Can't get user");
  }

  if (isEditingUser.value) {
    await apiClient.updateUser(selectedUser.value);
    notifications.notify({
      title: t('admin.settings.users.saved'),
      type: 'success',
    });
  } else {
    selectedUser.value = await apiClient.createUser(selectedUser.value);
    notifications.notify({
      title: t('admin.settings.users.created'),
      type: 'success',
    });
  }
  selectedUser.value = undefined;
  await resetPage();
});

const { doSubmit: deleteUser, isLoading: isDeleting } = useAsyncAction(async (_user: User) => {
  // eslint-disable-next-line no-alert
  if (!confirm(t('admin.settings.users.delete_confirm'))) {
    return;
  }

  await apiClient.deleteUser(_user);
  notifications.notify({ title: t('admin.settings.users.deleted'), type: 'success' });
  await resetPage();
});

function editUser(user: User) {
  selectedUser.value = deepClone(user);
}

function showAddUser() {
  selectedUser.value = { login: '' };
}

useWPTitle(computed(() => [t('admin.settings.users.users'), t('admin.settings.settings')]));
</script>
