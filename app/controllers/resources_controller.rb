# CONTROLLER – every journal page. You must be logged in,
# and you can only ever see, edit or delete YOUR OWN entries.
class ResourcesController < ApplicationController
  before_action :set_resource, only: [:show, :edit, :update, :destroy]


  # SECURITY: someone else's entry (or one that doesn't exist) looks exactly the same: "doesn't exist"
  rescue_from ActiveRecord::RecordNotFound do
    redirect_to root_path, alert: "That journal entry doesn't exist."
  end

# Home: the compass + life area bubbles (my entries, my chosen areas only)
  def index
    areas      = current_user.my_areas
    @compass   = my_entries.compass.slice(*areas)
    @attention = Resource.needs_attention(@compass)
    @totals    = my_entries.totals.slice(*areas)
  end


  # One life area page, e.g. /areas/money
  def area
    @area = Resource.area_from_slug(params[:slug])
    if @area.nil?
      redirect_to root_path, notice: "That life area doesn't exist"
      return
    end
    @resources = my_entries.where(assignment: @area).order(created_at: :desc)
  end


  # Dash Diary: all my entries, newest first
  def diary
    @resources = my_entries.order(created_at: :desc)
  end


  def show
  end


  def new
    @resource = my_entries.new(assignment: params[:area])
  end


  def create
    @resource = my_entries.new(resource_params)   # owner is set automatically to ME
    if @resource.save
      redirect_to @resource, notice: "Journal entry saved"
    else
      render :new, status: :unprocessable_content
    end
  end


  def edit
  end


  def update
    if @resource.update(resource_params)
      redirect_to @resource, notice: "Journal entry updated"
    else
      render :edit, status: :unprocessable_content
    end
  end


  def destroy
    @resource.destroy
    redirect_to root_path, notice: "Journal entry deleted", status: :see_other
  end


  private


  # Only the logged-in user's entries. EVERY page goes through this.
  def my_entries
    current_user.resources
  end


  # Looks for the entry ONLY among my entries. Someone else's ID → "doesn't exist".
  def set_resource
    @resource = my_entries.find(params[:id])
  end


  # Allowed form fields. user_id is NOT allowed, so nobody can hand an entry to someone else.
  def resource_params
    params.require(:resource).permit(:name, :link, :reflection, :assignment, :rating)
  end
end