class Comment < ApplicationRecord
  include MeiliSearch::Rails

  belongs_to :user
  has_many :notifications, as: :notifiable, dependent: :destroy

  validates :body, presence: true, length: { minimum: 2, maximum: 2000 }

  meilisearch do
    attribute :body, :username, :created_at
    searchable_attributes [ :body, :username ]
    filterable_attributes [ :user_id ]
    sortable_attributes [ :created_at ]
  end

  after_create :notify_mentioned_users

  def username
    user.username
  end

  private

  def notify_mentioned_users
    usernames = body.scan(/@(\w+)/).flatten.uniq
    User.where(username: usernames)
        .where.not(id: user_id)
        .each do |mentioned_user|
          Notification.create!(
            recipient: mentioned_user,
            actor: user,
            notifiable: self,
            action: "mentioned"
          )
        end
  end
end
