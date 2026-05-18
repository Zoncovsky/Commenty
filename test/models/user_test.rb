require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "requires username with letters, numbers, or underscores only" do
    user = User.new(
      email: "invalid@example.com",
      username: "bad name",
      password: "password123"
    )

    assert_not user.valid?
    assert_includes user.errors[:username], "only letters, numbers, underscores"
  end
end
