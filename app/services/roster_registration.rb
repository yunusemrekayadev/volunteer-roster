class RosterRegistration
  class Closed < StandardError; end
  class Forbidden < StandardError; end

  def self.join!(shift:, user:)
    raise Forbidden unless user.volunteer?

    shift.with_lock do
      raise Closed unless shift.open?

      shift.registrations.find_by(user: user) || shift.registrations.create!(
        user: user,
        status: shift.registrations.confirmed.count < shift.capacity ? :confirmed : :waitlisted
      )
    end
  end

  def self.leave!(shift:, user:)
    raise Forbidden unless user.volunteer?

    shift.with_lock do
      raise Closed unless shift.open?

      registration = shift.registrations.find_by(user: user)
      if registration
        registration.destroy!
        if registration.confirmed?
          shift.registrations.waitlisted.in_queue_order.first&.confirmed!
        end
      end
    end
  end
end
