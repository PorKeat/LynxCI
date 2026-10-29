import type { User } from '~/lib/api/types';

declare global {
  interface Window {
    LYNXCI_USER: User | undefined;
    LYNXCI_VERSION: string | undefined;
    LYNXCI_SKIP_VERSION_CHECK: boolean | undefined;
    LYNXCI_CSRF: string | undefined;
    LYNXCI_ROOT_PATH: string | undefined;
    LYNXCI_ENABLE_SWAGGER: boolean | undefined;
    LYNXCI_USER_REGISTERED_AGENTS: boolean | undefined;
    LYNXCI_MAX_PIPELINE_LOG_LINE_COUNT: number | undefined;
    LYNXCI_DEFAULT_CONFIG_PATHS: string[] | undefined;
    LYNXCI_PERM_SYNC_INTERVAL: number | undefined;
  }
}

export default () => ({
  user: window.LYNXCI_USER ?? null,
  version: window.LYNXCI_VERSION,
  skipVersionCheck: window.LYNXCI_SKIP_VERSION_CHECK === true || false,
  csrf: window.LYNXCI_CSRF ?? null,
  rootPath: window.LYNXCI_ROOT_PATH ?? '',
  enableSwagger: window.LYNXCI_ENABLE_SWAGGER === true || false,
  userRegisteredAgents: window.LYNXCI_USER_REGISTERED_AGENTS || false,
  maxPipelineLogLineCount: window.LYNXCI_MAX_PIPELINE_LOG_LINE_COUNT ?? 5000,
  defaultConfigPaths: window.LYNXCI_DEFAULT_CONFIG_PATHS || [],
  permSyncInterval: window.LYNXCI_PERM_SYNC_INTERVAL ?? 3600,
});
