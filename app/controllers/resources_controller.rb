# CONTROLLER – every journal page. You must be logged in,
# and you can only ever see, edit or delete YOUR OWN entries.
class ResourcesController < ApplicationController
  before_action :set_resource, only: [ :show, :edit, :update, :destroy ]

  # SECURITY: someone else's entry (or one that doesn't exist) looks exactly the same: "doesn't exist"
  rescue_from ActiveRecord::RecordNotFound do
    redirect_to root_path, alert: "That journal entry doesn't exist."
  end

  # Home: the compass + life area bubbles + gentle care (my entries only)
  def index
    @compass   = my_entries.bubble_counts(current_user, within: Time.current.all_week)
    @attention = Resource.needs_attention(@compass)
    @totals    = my_entries.bubble_counts(current_user)
    @care      = my_entries.care_list(current_user)   # "Areas that need care"
    @support   = my_entries.needs_support?            # 3+ hard days this week?
  end

  # One life area page, e.g. /areas/money
  def area
    @area = Resource.area_from_slug(params[:slug])
    if @area.nil?
      redirect_to root_path, notice: "That life area doesn't exist"
      return
    end
    # Only entries written under this bubble's CURRENT name (old names live in the Dash Diary).
    # with_attached_photo = load every photo in ONE database trip (fast, no N+1 queries)
    @resources = my_entries.with_attached_photo
                           .where(assignment: @area)
                           .tagged(current_user.label_for(@area))
                           .order(created_at: :desc)
  end

  # Dash Diary: ALL my entries (old and new), newest first, with one filter per tag (capitals ignored)
  def diary
    @tags = my_entries.distinct.pluck(:tag, :assignment)
                      .reject  { |tag, area| tag.blank? || area.blank? }   # BUG-02 fix: skip very old entries with no life area
                      .uniq    { |tag, _area| tag.to_s.downcase }          # "Faith" and "faith" = one button
                      .sort_by { |tag, _area| tag.to_s.downcase }
    @tag       = params[:tag].presence
    @resources = my_entries.with_attached_photo.order(created_at: :desc)   # photos loaded in one trip
    @resources = @resources.tagged(@tag) if @tag
  end

  # Insights: simple, accessible charts of MY current bubbles.
  #   ?chart=bar/line/donut/scatter/table   ?view=week/all/stars/hard (bar only)
  def insights
    @chart = Resource::CHART_TYPES.key?(params[:chart]) ? params[:chart] : "bar"    # only the 5 real charts
    @view  = Resource::INSIGHT_VIEWS.key?(params[:view]) ? params[:view] : "week"   # only the 4 real views

    case @chart
    when "bar"
      @numbers = my_entries.insights(current_user, @view)
      @max     = @view == "stars" ? 5 : [ @numbers.values.max.to_i, 1 ].max          # longest bar = 100%
    when "line"
      @weeks, trend = my_entries.weekly_trend(current_user)
      @trend        = trend.sort_by { |_area, counts| -counts.sum }.first(4).to_h   # max 4 lines, so it stays readable
      @hidden_lines = trend.size - @trend.size
    when "donut"
      @share = my_entries.bubble_counts(current_user)
    when "scatter"
      @points = my_entries.scatter_points(current_user)
    when "table"
      @all_numbers = Resource::INSIGHT_VIEWS.keys.index_with { |key| my_entries.insights(current_user, key) }
    end
  end

  def show
  end

  # New entry: Text by default, or Photo if the Photo button was pressed (?kind=photo)
  def new
    @resource = my_entries.new(assignment: params[:area], kind: params[:kind] == "photo" ? "photo" : "text")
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
    permitted = params.require(:resource).permit(:name, :link, :reflection, :caption, :assignment, :rating, :kind, :photo)
    permitted.delete(:photo) if permitted[:photo].blank?   # editing without choosing a new photo keeps the old one
    permitted
  end
end