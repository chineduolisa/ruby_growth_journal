class Resource < ApplicationRecord
  # The 5 parts of life an entry can belong to (the top 5 from my survey of 25 people).
  ASSIGNMENTS = ["Family and friends", "Wellbeing", "Health", "Money", "Work"]


  # Every journal entry needs a title. Spaces alone don't count.
  validates :name, presence: true


  # The life area must be one of the 5 above.
  validates :assignment, inclusion: { in: ASSIGNMENTS, message: "must be chosen" }


  # PURPOSE COMPASS: counts this week's entries for each life area.
  # Every area is included, even ones with 0, e.g. {"Health" => 2, "Money" => 0, ...}
  def self.compass
    counts = where(created_at: Time.current.all_week).group(:assignment).count
    ASSIGNMENTS.index_with { |area| counts.fetch(area, 0) }
  end


  # The life area with the fewest entries this week. The needle points here.
  def self.needs_most_attention(compass)
    compass.min_by { |_area, count| count }.first
  end
end