class HealthController < ActionController::Metal
  def show
    healthy = ActiveRecord::Base.connection_pool.with_connection do |connection|
      connection.select_value("SELECT EXISTS (SELECT 1 FROM shifts)") != nil
    end
    self.status = healthy ? 200 : 503
    self.content_type = "application/json"
    self.response_body = healthy ? '{"status":"ok"}' : '{"status":"unavailable"}'
  rescue ActiveRecord::ConnectionNotEstablished, ActiveRecord::StatementInvalid
    self.status = 503
    self.content_type = "application/json"
    self.response_body = '{"status":"unavailable"}'
  end
end
