import LynxCIClient from '~/lib/api';

import useConfig from './useConfig';

let apiClient: LynxCIClient | undefined;

export default (): LynxCIClient => {
  if (!apiClient) {
    const config = useConfig();
    const server = config.rootPath;
    const token = null;
    const csrf = config.csrf ?? null;

    apiClient = new LynxCIClient(server, token, csrf);
  }

  return apiClient;
};
