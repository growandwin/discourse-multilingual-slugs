import { withPluginApi } from "discourse/lib/plugins";

export default {
  name: "multilingual-slugs",

  initialize(container) {
    withPluginApi("1.8.0", (api) => {
      const siteSettings = container.lookup("site-settings:main");

      function parseLocaleDomainMap() {
        const raw = siteSettings.multilingual_slugs_locale_domain_map || "";
        const map = {};
        raw.split("|").forEach((entry) => {
          const parts = entry.split("=");
          if (parts.length === 2) {
            const loc = (parts[0] || "").trim();
            const host = (parts[1] || "").trim();
            if (loc && host) {
              map[loc] = host;
            }
          }
        });
        return map;
      }

      const localeDomainMap = parseLocaleDomainMap();

      function extractTopicIdFromURL() {
        const parts = window.location.pathname.split("/").filter(Boolean);
        let id = null;
        if (parts[0] === "t") {
          const maybeId = parts[2] || parts[1];
          if (maybeId && /^\d+$/.test(maybeId)) {
            id = maybeId;
          }
        }
        return id;
      }

      async function maybeRedirectToLocalizedSlug() {
        const topicId = extractTopicIdFromURL();
        if (!topicId) {
          return;
        }

        const locale = I18n.currentLocale && I18n.currentLocale();
        if (!locale) {
          return;
        }

        const targetHost = localeDomainMap[locale];
        if (!targetHost) {
          return;
        }

        try {
          const response = await fetch(
            `/multilingual-slugs/slug/${topicId}?locale=${encodeURIComponent(
              locale
            )}`
          );
          if (!response.ok) {
            return;
          }
          const data = await response.json();
          const slug = data.slug;
          const host = data.host || targetHost;

          if (!slug) {
            return;
          }

          const newUrl = `${window.location.protocol}//${host}/t/${slug}/${topicId}`;

          if (newUrl !== window.location.href) {
            window.location.href = newUrl;
          }
        } catch (e) {
          // console.error("multilingual-slugs redirect error", e);
        }
      }

      api.onAppEvent("page:changed", () => {
        maybeRedirectToLocalizedSlug();
      });

      api.onAppEvent("discourse:locale-changed", () => {
        maybeRedirectToLocalizedSlug();
      });
    });
  },
};
