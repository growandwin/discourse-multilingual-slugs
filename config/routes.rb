# frozen_string_literal: true

MultilingualSlugs::Engine.routes.draw do
  get "/slug/:topic_id" => "slugs#show"
end

Discourse::Application.routes.append do
  mount ::MultilingualSlugs::Engine, at: "/multilingual-slugs"
end
