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


  # Focal point must be one of the 5 life areas (or not chosen yet)
  validates :focal_point, inclusion: { in: Resource::ASSIGNMENTS }, allow_blank: true
end