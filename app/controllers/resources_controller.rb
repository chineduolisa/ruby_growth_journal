# CONTROLLER – decides what happens on each journal page
class ResourcesController < ApplicationController
  # Before view, edit, update or delete: find the entry first.
  before_action :set_resource, only: [:show, :edit, :update, :destroy]


  # Home page: the compass + the life area bubbles.
  def index
    @compass   = Resource.compass
    @attention = Resource.needs_attention(@compass)   # all areas tied on the lowest count
    @totals    = Resource.totals
  end


  # One life area's page, e.g. /areas/health
  def area
    @area = Resource.area_from_slug(params[:slug])
    # Unknown area in the web address? Go home.
    return redirect_to(root_path, notice: "That life area doesn't exist") unless @area


    @resources = Resource.where(assignment: @area).order(created_at: :desc)
  end


  # Dash Diary: every entry, newest first.
  def diary
    @resources = Resource.order(created_at: :desc)
  end


  # One entry's page. (set_resource already found it.)
  def show
  end


  # New entry page. If coming from a life area, that area is already picked.
  def new
    @resource = Resource.new(assignment: params[:area])
  end


  # Runs when you press Save on a NEW entry.
  def create
    @resource = Resource.new(resource_params)


    if @resource.save
      redirect_to @resource, notice: "Journal entry saved"
    else
      render :new, status: :unprocessable_content
    end
  end


  # Edit page: the form, filled in with this entry.
  def edit
  end


  # Runs when you press Save on an EDITED entry.
  def update
    if @resource.update(resource_params)
      redirect_to @resource, notice: "Journal entry updated"
    else
      render :edit, status: :unprocessable_content
    end
  end


  # Runs when you confirm Delete.
  def destroy
    @resource.destroy
    redirect_to root_url, notice: "Journal entry deleted", status: :see_other
  end


  private


  # Find the entry the user clicked on.
  def set_resource
    @resource = Resource.find(params[:id])
  end


  # Only allow these fields from the form, for safety.
  def resource_params
    params.require(:resource).permit(:name, :link, :reflection, :assignment, :rating)
  end
end