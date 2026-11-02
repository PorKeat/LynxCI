import { useStorage } from '@vueuse/core';
import { nextTick } from 'vue';
import { createI18n } from 'vue-i18n';

import { useDate } from './useDate';

export const SELECTABLE_LOCALES = ['en', 'km'] as const;
type SelectableLocale = (typeof SELECTABLE_LOCALES)[number];

function isSelectableLocale(locale: string): locale is SelectableLocale {
  return (SELECTABLE_LOCALES as readonly string[]).includes(locale);
}

export function getUserLanguage(): SelectableLocale {
  let browserLocale = navigator.language;
  if (!isSelectableLocale(browserLocale)) {
    browserLocale = browserLocale.split('-')[0];
  }
  if (!isSelectableLocale(browserLocale)) {
    browserLocale = 'en';
  }

  const selectedLocale = useStorage('lynx-ci:locale', browserLocale);
  if (!isSelectableLocale(selectedLocale.value)) {
    selectedLocale.value = 'en';
  }

  return selectedLocale.value as SelectableLocale;
}

const { setDateLocale } = useDate();
const userLanguage = getUserLanguage();
const fallbackLocale = 'en';
export const i18n = createI18n({
  locale: userLanguage,
  legacy: false,
  globalInjection: true,
  fallbackLocale,
});

const loadLocaleMessages = async (locale: string) => {
  const messages = (await import(`~/assets/locales/${locale}.json`)) as { default: any };

  i18n.global.setLocaleMessage(locale, messages.default);

  return nextTick();
};

export const setI18nLanguage = async (lang: string): Promise<void> => {
  if (!isSelectableLocale(lang)) {
    return;
  }
  if (!i18n.global.availableLocales.includes(lang)) {
    await loadLocaleMessages(lang);
  }
  i18n.global.locale.value = lang;
  await setDateLocale(lang);
};

loadLocaleMessages(fallbackLocale).catch(console.error);
loadLocaleMessages(userLanguage).catch(console.error);
setDateLocale(userLanguage).catch(console.error);
