# frozen_string_literal: true

module MultilingualSlugs
  class SlugBuilder
    # główny entrypoint
    def self.ensure_slugs_for_topic(topic, force: false)
      locales = SiteSetting.multilingual_slugs_locales.split(",").map(&:strip).reject(&:blank?)
      return if locales.empty?

      locales.each do |locale|
        ensure_locale_slug(topic, locale, force: force)
      end
    end

    def self.ensure_locale_slug(topic, locale, force:)
      record = TopicLocaleSlug.find_by(topic_id: topic.id, locale: locale)
      return if record && !force

      title_for_locale = translated_title(topic, locale)
      return if title_for_locale.blank?

      base_slug = Slug.for(title_for_locale)
      unique = unique_slug_for_locale(base_slug, locale, topic.id)

      if record
        record.update!(slug: unique)
      else
        TopicLocaleSlug.create!(topic_id: topic.id, locale: locale, slug: unique)
      end
    end

    # TODO: w przyszłości można podpiąć Discourse AI / content localization
    def self.translated_title(topic, locale)
      # Na start: jeśli locale == default_locale -> klasyczny tytuł
      return topic.title if locale.to_s == SiteSetting.default_locale

      # Możesz tu później dodać odczyt przetłumaczonego tytułu z custom_fields
      nil
    end

    # pilnowanie unikalności: slug, slug-2, slug-3...
    def self.unique_slug_for_locale(base_slug, locale, topic_id)
      slug = base_slug
      suffix = 2

      loop do
        conflict = TopicLocaleSlug.where(locale: locale, slug: slug)
        conflict = conflict.where.not(topic_id: topic_id) if topic_id

        break slug unless conflict.exists?

        slug = "#{base_slug}-#{suffix}"
        suffix += 1
      end
    end
  end
end
