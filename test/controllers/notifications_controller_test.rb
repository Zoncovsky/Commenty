require "test_helper"

class NotificationsControllerTest < ActionDispatch::IntegrationTest
  test "signed in user can mark a notification as read" do
    sign_in users(:kobe)

    patch mark_as_read_notification_url(notifications(:unread_for_kobe))

    assert_redirected_to notifications_url
    assert notifications(:unread_for_kobe).reload.read?
  end

  test "mark all as read only affects current user's notifications" do
    sign_in users(:kobe)

    patch mark_all_as_read_notifications_url

    assert notifications(:unread_for_kobe).reload.read?
    assert notifications(:read_for_kobe).reload.read?
    assert_not notifications(:unread_for_alice).reload.read?
  end
end
