# MODEL – a person who can log in. Each user owns their own journal entries.
class User < ApplicationRecord
  # Devise features switched on:
  #   database_authenticatable = log in with email + password (password hashed by bcrypt)
  #   registerable             = sign up, edit account, delete account
  #   recoverable              = forgot password
  #   rememberable             = "remember me" tick box
  #   validatable              = checks email format and password length
  #   trackable                = logs sign-in count, time and IP address
  #   lockable                 = locks the account after too many wrong passwords
  #   timeoutable              = logs you out after being idle
  devise :database_authenticatable, :registerable, :recoverable, :rememberable,
         :validatable, :trackable, :lockable, :timeoutable


  # Longest bubble name allowed, so every bubble looks neat
  BUBBLE_NAME_MAX = 20


  # Each user has their OWN entries. Deleting the account deletes their entries too.
  has_many :resources, dependent: :destroy


  # Name is needed for "Hello, [name]"
  validates :name, presence: true, length: { maximum: 50 }


  # Tidy the bubble names before checking them
  before_validation :tidy_bubble_names


  # Chosen bubbles, bubble names and focal point must all make sense
  validate :bubbles_must_be_valid


  # The life areas this user shows, always in the compass's usual order
  def my_areas
    Resource::ASSIGNMENTS & areas.to_a
  end


  # The name this user sees for a life area: their own name, or the original
  def label_for(area)
    area_labels.to_h[area].presence || area
  end


  # Back to the original 5 bubbles with their original names
  def reset_bubbles!
    update!(areas: Resource::ASSIGNMENTS, area_labels: {}, focal_point: nil)
  end


  private


  # Removes extra spaces; a blank name (or the original name) just means "use the original"
  def tidy_bubble_names
    self.area_labels = area_labels.to_h
                                  .transform_values { |label| label.to_s.squish }
                                  .reject { |area, label| label.blank? || label == area }
  end


  def bubbles_must_be_valid
    chosen = areas.to_a.reject(&:blank?)


    if chosen.empty?
      errors.add(:base, "Choose at least one bubble")
    elsif (chosen - Resource::ASSIGNMENTS).any?
      errors.add(:base, "You can only choose from the five bubbles")   # stops made-up areas
    end


    if (area_labels.keys - Resource::ASSIGNMENTS).any?
      errors.add(:base, "You can only rename the five bubbles")       # stops made-up slots
    end


    if area_labels.values.any? { |label| label.length > BUBBLE_NAME_MAX }
      errors.add(:base, "Bubble names can be up to #{BUBBLE_NAME_MAX} characters")
    end


    names = Resource::ASSIGNMENTS.map { |area| label_for(area).downcase }
    errors.add(:base, "Each bubble needs a different name") if names.uniq.size < names.size


    if focal_point.present? && !chosen.include?(focal_point)
      errors.add(:focal_point, "must be one of the bubbles you chose")
    end
  end
end
