# frozen_string_literal: true

class CreateTopicLocaleSlugs < ActiveRecord::Migration[7.0]
  def change
    create_table :topic_locale_slugs do |t|
      t.integer :topic_id, null: false
      t.string  :locale,   null: false
      t.string  :slug,     null: false

      t.timestamps
    end

    add_index :topic_locale_slugs, [:topic_id, :locale], unique: true, name: "idx_topic_locale_unique"
    add_index :topic_locale_slugs, [:locale, :slug],     unique: true, name: "idx_locale_slug_unique"
  end
end
