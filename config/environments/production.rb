Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false
  config.public_file_server.headers = { "Cache-Control" => "public, max-age=3600" }
  config.assume_ssl = ENV["ROSTER_TRUST_SSL_PROXY"] == "true"
  config.force_ssl = ENV["ROSTER_FORCE_SSL"] == "true"
  config.hosts = [ "localhost", "127.0.0.1", ENV["ROSTER_ALLOWED_HOST"] ].compact_blank
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")
  config.logger = ActiveSupport::TaggedLogging.logger($stdout)
  config.active_record.dump_schema_after_migration = false
end
