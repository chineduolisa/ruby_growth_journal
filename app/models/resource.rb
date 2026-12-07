# MODEL – the rules and counts for a journal entry
class Resource < ApplicationRecord
  # The 5 parts of life (the top 5 from my survey of 25 people).
  ASSIGNMENTS = ["Family and friends", "Wellbeing", "Health", "Money", "Work"]
  # Every entry belongs to one user (its owner)
  belongs_to :user


  # Where each life area sits on the compass (degrees clockwise from North).
  COMPASS_ANGLES = { "Family and friends" => 60, "Wellbeing" => 120, "Health" => 180, "Money" => 240, "Work" => 300 }


  # Every entry needs a title. Spaces alone don't count.
  # Max 100 characters so long titles can't break the layout (BUG-01 fix).
  validates :name, presence: true, length: { maximum: 100 }


  # The life area must be one of the 5 above.
  validates :assignment, inclusion: { in: ASSIGNMENTS, message: "must be chosen" }


  # Star rating: How was your day? Must be 1 to 5 stars.
  validates :rating, inclusion: { in: 1..5, message: "must be chosen (1 to 5 stars)" }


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


  # Turns a web address word like "family-and-friends" back into "Family and friends".
  def self.area_from_slug(slug)
    ASSIGNMENTS.find { |area| area.parameterize == slug }
  end
end

  
  