# CONTROLLER – your Settings: name, which bubbles show, bubble names and your focal point.
# There is no ID in the web address, so you can only ever change YOUR OWN settings.
class SettingsController < ApplicationController
  def edit
    @user    = current_user
    @welcome = !@user.set_up?   # first time here? show the welcome version
  end

  def update
    @user    = current_user
    @welcome = !@user.set_up?
    if @user.update(settings_params.merge(set_up: true))
      redirect_to root_path, notice: @welcome ? "Your compass is ready" : "Settings saved"
    else
      render :edit, status: :unprocessable_content
    end
  end

  # "Reset to original bubbles": all 5 back with their original names. Entries are NOT touched.
  def reset
    current_user.reset_bubbles!
    redirect_to edit_settings_path, notice: "Bubbles reset to the originals"
  end

  private

  # Only these settings can be changed here. Bubble names are only allowed for the 5 real slots.
  def settings_params
    allowed = params.require(:user).permit(:name, :focal_point, areas: [], area_labels: Resource::ASSIGNMENTS)
    allowed[:areas]       = allowed[:areas].to_a.reject(&:blank?) if allowed.key?(:areas)
    allowed[:area_labels] = allowed[:area_labels].to_h            if allowed.key?(:area_labels)
    allowed
  end
end
