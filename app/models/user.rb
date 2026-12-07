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


  # Each user has their OWN entries. Deleting the account deletes their entries too.
  has_many :resources, dependent: :destroy


  # Name is needed for "Hello, [name]"
  validates :name, presence: true, length: { maximum: 50 }


  # Chosen bubbles and focal point must make sense
  validate :areas_and_focal_point_must_be_valid


  # The life areas this user chose, always in the compass's usual order
  def my_areas
    Resource::ASSIGNMENTS & areas.to_a
  end


  private


  def areas_and_focal_point_must_be_valid
    chosen = areas.to_a.reject(&:blank?)


    if chosen.empty?
      errors.add(:areas, "must include at least one life area")
    elsif (chosen - Resource::ASSIGNMENTS).any?
      errors.add(:areas, "can only be the five life areas")   # stops made-up areas
    end


    if focal_point.present? && !chosen.include?(focal_point)
      errors.add(:focal_point, "must be one of the life areas you chose")
    end
  end
end