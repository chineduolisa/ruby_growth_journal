# MODEL – the rules and counts for a journal entry
class Resource < ApplicationRecord
  # Every entry belongs to one user (its owner)
  belongs_to :user

  # The 5 parts of life (the top 5 from my survey of 25 people).
  ASSIGNMENTS = ["Family and friends", "Wellbeing", "Health", "Money", "Work"]

  # Where each life area sits on the compass (degrees clockwise from North).
  COMPASS_ANGLES = { "Family and friends" => 60, "Wellbeing" => 120, "Health" => 180, "Money" => 240, "Work" => 300 }

  # Every entry needs a title. Spaces alone don't count.
  # Max 100 characters so long titles can't break the layout (BUG-01 fix).
  validates :name, presence: true, length: { maximum: 100 }

  # The life area must be one of the 5 above.
  validates :assignment, inclusion: { in: ASSIGNMENTS, message: "must be chosen" }

  # Star rating: How was your day? Must be 1 to 5 stars.
  validates :rating, inclusion: { in: 1..5, message: "must be chosen (1 to 5 stars)" }

  # Stamp the tag name the entry was written under (kept even if the bubble is renamed later)
  before_save :remember_tag

  # 🆕 Entries with this tag, ignoring capital letters ("Faith" = "faith")
  scope :tagged, ->(tag) { where("LOWER(resources.tag) = ?", tag.to_s.downcase) }

  # This week's entries per life area, e.g. {"Health" => 2, "Money" => 0, ...}
  def self.compass
    counts = where(created_at: Time.current.all_week).group(:assignment).count
    ASSIGNMENTS.index_with { |area| counts.fetch(area, 0) }
  end

  # EVERY area tied on the lowest count this week. They all need attention.
  def self.needs_attention(compass)
    lowest = compass.values.min
    compass.select { |_area, count| count == lowest }.keys
  end

  # All-time entries per life area (for the bubble row).
  def self.totals
    counts = group(:assignment).count
    ASSIGNMENTS.index_with { |area| counts.fetch(area, 0) }
  end

  # 🆕 Counts per bubble, ONLY for entries written under the bubble's CURRENT name (capitals ignored).
  # Rename Wellbeing → Faith and the old "Wellbeing" entries leave the bubble (they live on in the Dash Diary).
  def self.bubble_counts(user, within: nil)
    scope  = within ? where(created_at: within) : all
    counts = Hash.new(0)
    scope.group(:assignment, :tag).count.each do |(area, tag), number|
      counts[[area, tag.to_s.downcase]] += number            # "Faith" and "faith" add up together
    end
    user.my_areas.index_with { |area| counts[[area, user.label_for(area).downcase]] }
  end

    # ---------- Insights ----------

  # The 4 ways to view your bubbles on the Insights page: key => [title, simple explanation]
  INSIGHT_VIEWS = {
    "week"  => ["This week",     "How many entries you wrote in each bubble this week (Monday to today)."],
    "all"   => ["All time",      "Every entry you've ever written in each bubble."],
    "stars" => ["Average stars", "How your days went on average, out of 5 stars. 0 means no entries yet."],
    "hard"  => ["Hard days",     "Entries where your words sounded low or you gave 1–2 stars, in the last 30 days."]
  }

  # One number per CURRENT bubble (current names only), for the chosen view
  def self.insights(user, view)
    case view
    when "week" then bubble_counts(user, within: Time.current.all_week)
    when "all"  then bubble_counts(user)
    when "stars"
      user.my_areas.index_with { |area| where(assignment: area).tagged(user.label_for(area)).average(:rating).to_f.round(1) }
    when "hard"
      user.my_areas.index_with { |area| where(assignment: area).tagged(user.label_for(area)).where(created_at: 30.days.ago..).concerning.count }
    end
  end
  
  # Turns a web address word like "family-and-friends" back into "Family and friends".
  def self.area_from_slug(slug)
    ASSIGNMENTS.find { |area| area.parameterize == slug }
  end

  private

  # New entry, or its life area changed? Stamp the user's CURRENT name for that area.
  # Otherwise keep the old stamp (so old entries still say "Wellbeing" after a rename).
  def remember_tag
    self.tag = user.label_for(assignment) if tag.blank? || will_save_change_to_assignment?
  end
end
  