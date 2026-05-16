module CommentsHelper
  AVATAR_COLORS = %w[
    bg-emerald-50 border-emerald-200 text-emerald-800
    bg-blue-50 border-blue-200 text-blue-800
    bg-pink-50 border-pink-200 text-pink-800
    bg-amber-50 border-amber-200 text-amber-800
    bg-violet-50 border-violet-200 text-violet-800
  ].freeze

  def avatar_color(user)
    AVATAR_COLORS[user.id % AVATAR_COLORS.size]
  end

  def highlight_mentions(body)
    html = h(body).gsub(/@(\w+)/) do
      %(<a href="#" class="text-blue-600 font-medium hover:underline">@#{$1}</a>)
    end
    html.html_safe
  end
end
