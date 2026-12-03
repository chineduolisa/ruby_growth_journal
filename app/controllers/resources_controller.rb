class ResourcesController < ApplicationController
  # Home page: get all journal entries to show in the list.
  def index
     @resources = Resource.order(created_at: :desc)
  end


  # New entry page: an empty entry for the form to fill in.
  def new
    @resource = Resource.new
  end


  # Runs when you press Save.
  def create
    @resource = Resource.new(resource_params)


    if @resource.save
      # Saved: go back to the home page.
      redirect_to root_url
    else
      # Not saved (e.g. no title): show the form again with the error.
      # 422 tells the browser "this didn't work", so the message shows.
      render :new, status: :unprocessable_content
    end
  end


  # Runs when you press Delete.
  def destroy
    Resource.find(params[:id]).destroy
    redirect_to root_url
  end


  private


  # Only allow these fields from the form, for safety.
  def resource_params
    params.require(:resource).permit(:name, :link)
  end
end