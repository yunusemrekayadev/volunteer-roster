require "test_helper"

class RosterFlowTest < ActionDispatch::IntegrationTest
  include RosterFixtures

  setup do
    Rails.cache.clear
    @coordinator = user("Maya", "coordinator")
    @volunteer = user("Deniz")
    @shift = @coordinator.shifts.create!(shift_attributes)
  end

  test "anonymous visitors must sign in and incorrect credentials are localized" do
    get "/tr"
    assert_redirected_to "/tr/sign-in"
    post "/tr/sign-in", params: { email: @volunteer.email, password: "wrong-password" }
    assert_response 422
    assert_includes response.body, "E-posta adresinizi ve şifrenizi kontrol edin."
  end

  test "both languages show localized shift content and preserve the selected category" do
    sign_in(@volunteer)
    get "/en", params: { category: "food" }
    assert_response :success
    assert_select "html[lang=en]"
    assert_select "a[href='/tr?category=food']", text: "TR"
    assert_select "a", text: "Pantry shift"
    get "/tr", params: { category: "outdoors" }
    assert_select "html[lang=tr]"
    assert_select "a", text: "Gıda vardiyası", count: 0
    get "/tr/shifts/#{@shift.id}"
    assert_select "h1", "Gıda vardiyası"
  end

  test "coordinator publishes a valid shift and sees its roster" do
    sign_in(@coordinator)
    get "/en/shifts/new"
    assert_response :success
    assert_select "form[aria-label='Create shift']"
    post "/en/shifts", params: { shift: shift_attributes.merge(title: "", capacity: 0) }
    assert_response 422
    assert_select "[role=alert]"
    assert_difference("Shift.count") do
      post "/en/shifts", params: { shift: shift_attributes.merge(title: "New shift") }
    end
    follow_redirect!
    assert_select "h1", "New shift"
    assert_select "h2", "Volunteer roster"
  end

  test "volunteer can register and withdraw but cannot create shifts or see other volunteers" do
    colleague = user("Robin")
    RosterRegistration.join!(shift: @shift, user: colleague)
    sign_in(@volunteer)
    post "/en/shifts", params: { shift: shift_attributes }
    assert_response :forbidden
    post "/en/shifts/#{@shift.id}/registration"
    assert_redirected_to "/en/shifts/#{@shift.id}"
    follow_redirect!
    assert_select "[role=status]", "You joined the waitlist."
    assert_select "h2", text: "Volunteer roster", count: 0
    assert_includes response.body, "Waitlist position: 1"
    assert_not_includes response.body, colleague.name
    get "/en/my-shifts"
    assert_select "a", text: @shift.title
    delete "/en/shifts/#{@shift.id}/registration"
    follow_redirect!
    assert_select "[role=status]", "Your sign-up was cancelled."
    assert_nil @volunteer.registrations.find_by(shift: @shift)
  end

  test "sign out clears the session and disabled demo sign-in returns 404" do
    sign_in(@volunteer)
    delete "/en/sign-out"
    assert_redirected_to "/en/sign-in"
    get "/en"
    assert_redirected_to "/en/sign-in"
    disabled = ENV["DEMO_MODE"]
    ENV["DEMO_MODE"] = "false"
    post "/en/demo", params: { role: "volunteer" }
    assert_response :not_found
  ensure
    ENV["DEMO_MODE"] = disabled
  end

  test "coordinators cannot join shifts and the health endpoint checks PostgreSQL" do
    sign_in(@coordinator)
    post "/en/shifts/#{@shift.id}/registration"
    assert_response :forbidden
    get "/up"
    assert_response :success
    assert_equal({ "status" => "ok" }, response.parsed_body)
  end

  private

  def sign_in(account)
    post "/en/sign-in", params: { email: account.email, password: RosterFixtures::PASSWORD }
    assert_redirected_to "/en"
  end
end
