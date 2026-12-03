class Resource < ApplicationRecord
  # The 5 parts of life an entry can belong to (the top 5 from my survey of 25 people).
  ASSIGNMENTS = ["Family and friends", "Wellbeing", "Health", "Money", "Work"]


  # Every journal entry needs a title. Spaces alone don't count.
  validates :name, presence: true


  # The life area must be one of the 5 above.
  validates :assignment, inclusion: { in: ASSIGNMENTS, message: "must be chosen" }
end