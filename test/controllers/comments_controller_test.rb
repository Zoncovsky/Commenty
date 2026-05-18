require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  test "redirects guests from index" do
    get comments_url

    assert_redirected_to new_user_session_url
  end

  test "signed in user can create a comment" do
    sign_in users(:lebron)

    assert_difference("Comment.count", 1) do
      post comments_url, params: { comment: { body: "Fresh comment" } }
    end

    assert_redirected_to comments_url
    assert_equal "Comment posted", flash[:notice]
  end

  test "user cannot delete someone else's comment" do
    sign_in users(:lebron)

    assert_no_difference("Comment.count") do
      delete comment_url(comments(:another_comment))
    end

    assert_redirected_to comments_url
    assert_equal "Not authorized", flash[:alert]
  end
end
