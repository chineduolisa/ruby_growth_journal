class Resource < ApplicationRecord
  # Every journal entry needs a title.
  # If the title is empty, the app won't save it and shows a message instead.
  validates :name, presence: true
end