# CONTROLLER – your Settings: name, which bubbles show, and your focal point.
# There is no ID in the web address, so you can only ever change YOUR OWN settings.
class SettingsController < ApplicationController
  def edit
    @user = current_user
  end


  def update
    @user = current_user
    if @user.update(settings_params)
      redirect_to root_path, notice: "Settings saved"
    else
      render :edit, status: :unprocessable_content
    end
  end


  private


  # Only these 3 settings can be changed here (not email, password or anything else)
  def settings_params
    allowed = params.require(:user).permit(:name, :focal_point, areas: [])
    allowed[:areas] = allowed[:areas].to_a.reject(&:blank?) if allowed.key?(:areas)
    allowed
  end
end