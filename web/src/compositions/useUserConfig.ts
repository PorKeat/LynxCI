import { useStorage } from '@vueuse/core';
import { computed } from 'vue';

interface UserConfig {
  isPipelineFeedOpen: boolean;
  redirectUrl: string;
  collapseLogGroupsByDefault: boolean;
  density: 'comfortable' | 'compact';
  focusMode: boolean;
  pinnedRepos: number[];
}

const config = useStorage<UserConfig>(
  'lynx-ci:user-config',
  {
    isPipelineFeedOpen: false,
    redirectUrl: '',
    collapseLogGroupsByDefault: true,
    density: 'comfortable',
    focusMode: false,
    pinnedRepos: [],
  },
  undefined,
  { mergeDefaults: true },
);

export default () => ({
  setUserConfig<T extends keyof UserConfig>(key: T, value: UserConfig[T]): void {
    config.value = { ...config.value, [key]: value };
  },
  userConfig: computed(() => config.value),
});
