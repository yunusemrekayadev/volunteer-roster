class SessionsController < ApplicationController
  DEMO_ACCOUNTS = {
    "coordinator" => "maya@example.test",
    "volunteer" => "deniz@example.test",
    "alternate" => "alex@example.test"
  }.freeze

  skip_before_action :require_user, only: %i[new create demo]
  rate_limit to: 15, within: 1.minute, only: %i[create demo], with: -> {
    flash.now[:alert] = t("notice.rate_limited")
    render :new, status: :too_many_requests
  }

  def new
    redirect_to board_path if current_user
  end

  def create
    user = User.authenticate_by(email: params[:email].to_s.strip.downcase[0, 254], password: params[:password].to_s)
    if user
      begin_session(user)
    else
      flash.now[:alert] = t("notice.sign_in_failed")
      render :new, status: :unprocessable_content
    end
  end

  def demo
    raise ActiveRecord::RecordNotFound unless demo_enabled?

    email = DEMO_ACCOUNTS.fetch(params[:role].to_s) { raise ActiveRecord::RecordNotFound }
    begin_session(User.find_by!(email: email))
  end

  def destroy
    reset_session
    redirect_to sign_in_path, status: :see_other
  end

  private

  def begin_session(user)
    reset_session
    session[:user_id] = user.id
    redirect_to board_path, status: :see_other
  end
end
