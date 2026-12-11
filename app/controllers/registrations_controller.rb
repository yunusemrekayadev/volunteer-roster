class RegistrationsController < ApplicationController
  before_action :require_volunteer

  def create
    shift = Shift.find(params[:shift_id])
    registration = RosterRegistration.join!(shift: shift, user: current_user)
    redirect_to shift_path(shift), status: :see_other, notice: t("notice.#{registration.status}")
  rescue RosterRegistration::Closed
    redirect_to shift_path(shift), status: :see_other, alert: t("notice.closed")
  end

  def destroy
    shift = Shift.find(params[:shift_id])
    RosterRegistration.leave!(shift: shift, user: current_user)
    redirect_to shift_path(shift), status: :see_other, notice: t("notice.left")
  rescue RosterRegistration::Closed
    redirect_to shift_path(shift), status: :see_other, alert: t("notice.closed")
  end
end
