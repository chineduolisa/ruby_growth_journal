# HELPERS – small tools every view (page) can use
module ApplicationHelper
  # The name the logged-in user sees for a life area: their own name, or the original
  def area_label(area)
    user_signed_in? ? current_user.label_for(area) : area
  end
end
