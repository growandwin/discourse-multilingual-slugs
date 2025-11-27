# frozen_string_literal: true

# name: discourse-multilingual-slugs
# about: Per-locale slugs and cross-domain redirects for topics
# version: 0.1
# authors: Jarek + ChatGPT
# url: https://example.com/discourse-multilingual-slugs

enabled_site_setting :multilingual_slugs_enabled

after_initialize do
  module ::MultilingualSlugs
    PLUGIN_NAME = "discourse-multilingual-slugs"

    class Engine < ::Rails::Engine
      engine_name PLUGIN_NAME
      isolate_namespace MultilingualSlugs
    end
  end

  require_relative "app/models/multilingual_slugs/topic_locale_slug"
  require_relative "app/services/multilingual_slugs/slug_builder"
  require_relative "app/controllers/multilingual_slugs/slugs_controller"

  # Hook po utworzeniu tematu
  DiscourseEvent.on(:topic_created) do |topic, opts, user|
    next unless SiteSetting.multilingual_slugs_enabled

    MultilingualSlugs::SlugBuilder.ensure_slugs_for_topic(topic)
  end

  # Opcjonalnie też po zmianie tytułu:
  DiscourseEvent.on(:topic_edited) do |topic, editor|
    next unless SiteSetting.multilingual_slugs_enabled

    MultilingualSlugs::SlugBuilder.ensure_slugs_for_topic(topic, force: false)
  end
end
