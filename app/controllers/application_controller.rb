class ApplicationController < ActionController::Base
  around_action :use_locale
  before_action :disable_storage, :require_user
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from RosterRegistration::Forbidden, with: :forbidden

  helper_method :current_user, :demo_enabled?

  def default_url_options
    { locale: I18n.locale }
  end

  private

  def use_locale(&action)
    I18n.with_locale(request.path_parameters[:locale] || I18n.default_locale, &action)
  end

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.find_by(id: session[:user_id])
  end

  def require_user
    redirect_to sign_in_path unless current_user
  end

  def require_coordinator
    forbidden unless current_user.coordinator?
  end

  def require_volunteer
    forbidden unless current_user.volunteer?
  end

  def disable_storage
    response.headers["Cache-Control"] = "no-store"
  end

  def demo_enabled?
    ENV["DEMO_MODE"] == "true"
  end

  def forbidden
    render "shared/forbidden", status: :forbidden
  end

  def not_found
    render "shared/not_found", status: :not_found
  end
end
