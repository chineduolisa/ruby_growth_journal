# SECURITY SETTINGS for login (these override the defaults in devise.rb)
Devise.setup do |config|
  # Passwords must be at least 8 characters
  config.password_length = 8..128


  # Lock the account after 5 wrong passwords; it unlocks itself after 15 minutes
  config.lock_strategy        = :failed_attempts
  config.maximum_attempts     = 5
  config.unlock_strategy      = :time
  config.unlock_in            = 15.minutes
  config.last_attempt_warning = true   # warns the user before the final try


  # Log the user out after 30 minutes of doing nothing
  config.timeout_in = 30.minutes


  # Never reveal whether an email has an account (stops people fishing for emails)
  config.paranoid = true


  # Logging out also cancels "remember me" everywhere
  config.expire_all_remember_me_on_sign_out = true
end
