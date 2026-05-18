require "test_helper"

class CommentTest < ActiveSupport::TestCase
  test "creates notifications for unique mentioned users except the author" do
    assert_difference("Notification.count", 2) do
      users(:lebron).comments.create!(body: "Hey @kobe and @jordan and @kobe and @lebron")
    end

    recipients = Notification.order(:id).last(2).map(&:recipient).sort_by(&:id)

    assert_equal [ users(:kobe), users(:jordan) ].sort_by(&:id), recipients
  end

  test "requires at least two characters in the body" do
    comment = users(:lebron).comments.build(body: "a")

    assert_not comment.valid?
    assert_includes comment.errors[:body], "is too short (minimum is 2 characters)"
  end
end
