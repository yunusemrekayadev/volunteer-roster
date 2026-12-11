require "test_helper"

class RosterRegistrationTest < ActiveSupport::TestCase
  include RosterFixtures

  setup do
    @coordinator = user("Maya", "coordinator")
    @first = user("Deniz")
    @second = user("Alex")
    @third = user("Robin")
    @shift = @coordinator.shifts.create!(shift_attributes)
  end

  test "waitlists oversubscribed volunteers and promotes the earliest when a seat opens" do
    assert RosterRegistration.join!(shift: @shift, user: @first).confirmed?
    assert RosterRegistration.join!(shift: @shift, user: @second).waitlisted?
    assert RosterRegistration.join!(shift: @shift, user: @third).waitlisted?

    RosterRegistration.leave!(shift: @shift, user: @first)

    assert_equal [ @second.id ], @shift.registrations.confirmed.pluck(:user_id)
    assert_equal [ @third.id ], @shift.registrations.waitlisted.pluck(:user_id)
  end

  test "repeated submissions preserve the same registration and cancelling a waitlist entry does not open a seat" do
    first_registration = RosterRegistration.join!(shift: @shift, user: @first)
    assert_equal first_registration, RosterRegistration.join!(shift: @shift, user: @first)
    RosterRegistration.join!(shift: @shift, user: @second)
    RosterRegistration.join!(shift: @shift, user: @third)

    RosterRegistration.leave!(shift: @shift, user: @second)
    RosterRegistration.leave!(shift: @shift, user: @second)

    assert_equal [ @first.id ], @shift.registrations.confirmed.pluck(:user_id)
    assert_equal [ @third.id ], @shift.registrations.waitlisted.pluck(:user_id)
  end

  test "started shifts are closed and a coordinator cannot register" do
    assert_raises(RosterRegistration::Forbidden) { RosterRegistration.join!(shift: @shift, user: @coordinator) }
    assert_raises(RosterRegistration::Forbidden) { RosterRegistration.leave!(shift: @shift, user: @coordinator) }
    travel_to @shift.starts_at do
      assert_raises(RosterRegistration::Closed) { RosterRegistration.join!(shift: @shift, user: @first) }
      assert_raises(RosterRegistration::Closed) { RosterRegistration.leave!(shift: @shift, user: @first) }
    end
  end

  test "database enforces one registration per volunteer per shift" do
    RosterRegistration.join!(shift: @shift, user: @first)
    assert_raises(ActiveRecord::RecordNotUnique) do
      Registration.transaction(requires_new: true) { @shift.registrations.create!(user: @first, status: :waitlisted) }
    end
  end
end

class RosterConcurrencyTest < ActiveSupport::TestCase
  self.use_transactional_tests = false
  include RosterFixtures

  test "two concurrent requests cannot both take the final seat" do
    coordinator = user("ConcurrentCoordinator", "coordinator")
    volunteers = [ user("ConcurrentA"), user("ConcurrentB") ]
    shift = coordinator.shifts.create!(shift_attributes)
    ready = Queue.new
    start = Queue.new
    request_threads = volunteers.map do |volunteer|
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          ready.push(true)
          start.pop
          RosterRegistration.join!(shift: Shift.find(shift.id), user: volunteer).status
        end
      end
    end
    2.times { ready.pop }
    2.times { start.push(true) }

    assert_equal %w[confirmed waitlisted], request_threads.map(&:value).sort
    assert_equal 1, shift.registrations.confirmed.count
  ensure
    if shift&.persisted?
      Registration.where(shift_id: shift.id).delete_all
      Shift.where(id: shift.id).delete_all
    end
    User.where(id: [ coordinator, *volunteers ].compact.map(&:id)).delete_all
  end
end
