class ShiftsController < ApplicationController
  before_action :require_coordinator, only: %i[new create]
  before_action :require_volunteer, only: :mine

  def index
    scope = Shift.upcoming
    @metrics = {
      upcoming: scope.count,
      confirmed: Registration.confirmed.where(shift_id: scope.reorder(nil)).count,
      waiting: Registration.waitlisted.where(shift_id: scope.reorder(nil)).count
    }
    @category = params[:category] if Shift::CATEGORIES.include?(params[:category])
    @page = [ params[:page].to_i, 1 ].max.clamp(1, 10_000)
    scope = scope.where(category: @category) if @category
    @shifts = scope.limit(13).offset((@page - 1) * 12).to_a
    @next_page = @shifts.size > 12
    @shifts = @shifts.first(12)
    @confirmed = Registration.confirmed.where(shift_id: @shifts).group(:shift_id).count
    @registrations = current_user.registrations.where(shift_id: @shifts).index_by(&:shift_id)
  end

  def show
    @shift = Shift.find(params[:id])
    @registration = current_user.registrations.find_by(shift: @shift)
    @confirmed = @shift.registrations.confirmed.count
    if @registration&.waitlisted?
      @waitlist_position = @shift.registrations.waitlisted
        .where("(created_at, id) < (?, ?)", @registration.created_at, @registration.id).count + 1
    end
    @roster = @shift.registrations.in_queue_order.includes(:user).to_a if current_user.coordinator?
  end

  def mine
    @registrations = current_user.registrations.includes(:shift).joins(:shift).order("shifts.starts_at ASC")
  end

  def new
    @shift = Shift.new(capacity: 8)
  end

  def create
    @shift = current_user.shifts.build(params.require(:shift).permit(
      :title, :title_tr, :description, :description_tr, :location, :location_tr, :category, :starts_at, :ends_at, :capacity
    ))
    if @shift.save
      redirect_to shift_path(@shift), status: :see_other, notice: t("notice.shift_created")
    else
      render :new, status: :unprocessable_content
    end
  end
end
