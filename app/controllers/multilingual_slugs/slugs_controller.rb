# frozen_string_literal: true

module MultilingualSlugs
  class SlugsController < ::ApplicationController
    requires_plugin MultilingualSlugs::PLUGIN_NAME

    def show
      topic_id = params.require(:topic_id)
      locale   = params.require(:locale)

      record = TopicLocaleSlug.find_by(topic_id: topic_id, locale: locale)
      host = domain_for_locale(locale)

      render json: {
        slug: record&.slug,
        host: host
      }
    end

    private

    def domain_for_locale(locale)
      raw = SiteSetting.multilingual_slugs_locale_domain_map.to_s
      pairs = raw.split("|").map { |p| p.split("=").map(&:strip) }.select { |a| a.size == 2 }
      mapping = pairs.to_h
      mapping[locale] || request.host
    end
  end
end
