<template>
  <Settings :title="$t('user.settings.cli_and_api.cli_and_api')" :description="$t('user.settings.cli_and_api.desc')">
    <InputField :label="$t('user.settings.cli_and_api.cli_usage')">
      <template #titleActions>
        <Button
          class="ml-auto"
          color="glass"
          start-icon="download"
          :text="$t('user.settings.cli_and_api.download_cli')"
          :to="cliDownload"
        />
      </template>
      <pre class="code-box">{{ usageWithCli }}</pre>
    </InputField>

    <InputField :label="$t('user.settings.cli_and_api.token')">
      <template #titleActions>
        <Button class="ml-auto" color="glass" :text="$t('user.settings.cli_and_api.reset_token')" @click="resetToken" />
      </template>
      <pre class="code-box">{{ token }}</pre>
    </InputField>

    <InputField :label="$t('user.settings.cli_and_api.api_usage')">
      <template #titleActions>
        <Button
          v-if="enableSwagger"
          class="ml-auto"
          color="glass"
          start-icon="forge"
          :text="$t('user.settings.cli_and_api.swagger_ui')"
          :to="`${address}/swagger/index.html`"
        />
      </template>
      <pre class="code-box">{{ usageWithCurl }}</pre>
    </InputField>
  </Settings>
</template>

<script lang="ts" setup>
import { computed, onMounted, ref } from 'vue';
import { useI18n } from 'vue-i18n';

import Button from '~/components/atomic/Button.vue';
import InputField from '~/components/form/InputField.vue';
import Settings from '~/components/layout/Settings.vue';
import useApiClient from '~/compositions/useApiClient';
import useConfig from '~/compositions/useConfig';
import { useWPTitle } from '~/compositions/useWPTitle';

const { rootPath, enableSwagger } = useConfig();

const apiClient = useApiClient();
const token = ref<string | undefined>();

onMounted(async () => {
  token.value = await apiClient.getToken();
});

const address = `${window.location.protocol}//${window.location.host}${rootPath}`; // port is included in location.host

const usageWithCurl = computed(() => {
  let usage = `export LYNXCI_SERVER="${address}"\n`;
  usage += `export LYNXCI_TOKEN="${token.value}"\n`;
  usage += `\n`;
  usage += `curl -i -H "Authorization: Bearer \${LYNXCI_TOKEN}" "\${LYNXCI_SERVER}/api/user"`;
  return usage;
});

const usageWithCli = `# lynx-ci-cli setup --server ${address}`;

const cliDownload = 'https://github.com/PorKeat/LynxCI/releases';

const resetToken = async () => {
  token.value = await apiClient.resetToken();
  window.location.href = `${address}/logout`;
};

const { t } = useI18n();
useWPTitle(computed(() => [t('user.settings.cli_and_api.cli_and_api'), t('user.settings.settings')]));
</script>
