require "test_helper"

class ShiftTest < ActiveSupport::TestCase
  include RosterFixtures

  setup do
    @coordinator = user("Maya", "coordinator")
  end

  test "requires a future shift, valid duration, capacity and category" do
    past = Time.current - 1.day
    shift = @coordinator.shifts.new(shift_attributes.merge(
      starts_at: past, ends_at: past - 1.hour, capacity: 101, category: "invalid"
    ))
    assert_not shift.valid?
    %i[starts_at ends_at capacity category].each { |key| assert shift.errors[key].present? }
    shift.starts_at = Time.current + 1.day
    shift.ends_at = shift.starts_at + 25.hours
    shift.validate
    assert shift.errors.of_kind?(:ends_at, :shift_window)
  end

  test "localizes Turkish content and falls back to the stored default" do
    shift = @coordinator.shifts.build(shift_attributes.merge(location_tr: ""))
    I18n.with_locale(:tr) do
      assert_equal "Gıda vardiyası", shift.localized(:title)
      assert_equal "Test hall", shift.localized(:location)
    end
    I18n.with_locale(:en) { assert_equal "Pantry shift", shift.localized(:title) }
  end

  test "database rejects invalid capacity even when model validation is bypassed" do
    shift = @coordinator.shifts.create!(shift_attributes)
    assert_raises(ActiveRecord::StatementInvalid) do
      Shift.transaction(requires_new: true) { shift.update_column(:capacity, 0) }
    end
    assert_equal 1, shift.reload.capacity
  end
end
