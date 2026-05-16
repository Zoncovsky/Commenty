class ApplicationController < ActionController::Base
  include Pagy::Method

  allow_browser versions: :modern
  before_action :authenticate_user!, unless: :devise_controller?
  before_action :configure_permitted_parameters, if: :devise_controller?
  layout :set_layout

  private

  def set_layout
    devise_controller? ? "devise" : "application"
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up,          keys: [ :username ])
    devise_parameter_sanitizer.permit(:account_update,   keys: [ :username ])
  end
end
