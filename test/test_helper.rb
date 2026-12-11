ENV["RAILS_ENV"] ||= "test"

require "simplecov"
SimpleCov.start "rails" do
  minimum_coverage 65
end

require_relative "../config/environment"
require "rails/test_help"

module RosterFixtures
  PASSWORD = "A-local-test-password-52"

  def user(name, role = "volunteer")
    User.create!(name: name, email: "#{name.downcase}@example.test", role: role, password: PASSWORD)
  end

  def shift_attributes
    starts_at = Time.current.change(sec: 0) + 2.days
    {
      title: "Pantry shift", title_tr: "Gıda vardiyası", description: "Prepare pantry boxes.",
      description_tr: "Gıda kolileri hazırlayın.", location: "Test hall", location_tr: "Test salonu",
      category: "food", starts_at: starts_at, ends_at: starts_at + 2.hours, capacity: 1
    }
  end
end
