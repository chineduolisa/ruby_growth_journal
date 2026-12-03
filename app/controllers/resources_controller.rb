class ResourcesController < ApplicationController
  # Before view, edit, update or delete: find the entry first.
  before_action :set_resource, only: [:show, :edit, :update, :destroy]


  # Home page: the compass, plus entries (newest first).
  def index
    @compass = Resource.compass
    @focus   = Resource.needs_most_attention(@compass)


    @resources = Resource.order(created_at: :desc)


    # If a life area bubble was clicked, only show that area's entries.
    if Resource::ASSIGNMENTS.include?(params[:area])
      @area = params[:area]
      @resources = @resources.where(assignment: @area)
    end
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
    params.require(:resource).permit(:name, :link, :reflection, :assignment)
  end
end