require_relative "boot"

require "rails"
require "active_support/core_ext/numeric/time"
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module VolunteerRoster
  class Application < Rails::Application
    config.load_defaults 8.1
    config.time_zone = "Istanbul"
    config.i18n.available_locales = %i[tr en]
    config.i18n.default_locale = :tr
    config.session_store :cookie_store, key: "_volunteer_roster", same_site: :lax, expire_after: 8.hours
    config.filter_parameters += %i[password demo_password secret_key_base]
  end
end
