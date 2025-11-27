# frozen_string_literal: true

module MultilingualSlugs
  class TopicLocaleSlug < ::ActiveRecord::Base
    self.table_name = "topic_locale_slugs"

    belongs_to :topic

    validates :topic_id, presence: true
    validates :locale, presence: true
    validates :slug, presence: true

    validates :slug, uniqueness: { scope: :locale }
    validates :locale, uniqueness: { scope: :topic_id }
  end
end
