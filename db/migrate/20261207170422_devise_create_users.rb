# frozen_string_literal: true


# MIGRATION – creates the users table (one row per person who signs up)
class DeviseCreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      ## Login details (password is HASHED by bcrypt, never stored as plain text)
      t.string :email,              null: false, default: ""
      t.string :encrypted_password, null: false, default: ""


      ## About the user
      t.string :name, null: false, default: ""   # for "Hello, [name]"
      t.string :focal_point                      # their priority life area


      ## Forgot password
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at


      ## Remember me
      t.datetime :remember_created_at


      ## Trackable: logs every sign-in (how many, when, from which IP)
      t.integer  :sign_in_count, default: 0, null: false
      t.datetime :current_sign_in_at
      t.datetime :last_sign_in_at
      t.string   :current_sign_in_ip
      t.string   :last_sign_in_ip


      ## Lockable: locks the account after too many wrong passwords
      t.integer  :failed_attempts, default: 0, null: false
      t.string   :unlock_token
      t.datetime :locked_at


      t.timestamps null: false
    end


    add_index :users, :email,                unique: true   # no two accounts with one email
    add_index :users, :reset_password_token, unique: true
    add_index :users, :unlock_token,         unique: true
  end
end
