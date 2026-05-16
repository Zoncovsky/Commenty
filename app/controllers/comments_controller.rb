class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_comment, only: [ :edit, :update, :destroy ]
  before_action :authorize_comment!, only: [ :edit, :update, :destroy ]

  def index
    @comment = Comment.new

    if params[:q].present?
      results = Comment.search(params[:q])
      @pagy, @comments = pagy(:offset, results, limit: 15)
    else
      @pagy, @comments = pagy(:offset, Comment.includes(:user).order(created_at: :desc), limit: 15)
    end
  end

  def create
    @comment = current_user.comments.build(comment_params)

    if @comment.save
      redirect_to comments_path, notice: "Comment posted"
    else
      @pagy, @comments = pagy(:offset, Comment.includes(:user).order(created_at: :desc), limit: 15)
      render :index, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @comment.update(comment_params)
      redirect_to comments_path, notice: "Comment updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @comment.destroy
    redirect_to comments_path, notice: "Comment deleted"
  end

  private

  def set_comment
    @comment = Comment.find(params[:id])
  end

  def authorize_comment!
    redirect_to comments_path, alert: "Not authorized" unless @comment.user == current_user
  end

  def comment_params
    params.require(:comment).permit(:body)
  end
end
