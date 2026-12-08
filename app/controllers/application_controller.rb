# CONTROLLER – the parent of every controller. Rules here apply to the WHOLE app.
class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern


  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes


  # SECURITY: every page needs you to be logged in (Devise checks this)
  before_action :authenticate_user!


  # Let Devise accept our extra fields on sign-up and when editing your account
  before_action :configure_permitted_parameters, if: :devise_controller?


  private

  # After logging in: brand-new users set up their compass first, everyone else goes home
  def after_sign_in_path_for(user)
    user.set_up? ? super : edit_settings_path
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :name, :focal_point ])
  end
end
