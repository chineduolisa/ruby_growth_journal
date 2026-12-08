# MIGRATION – each journal entry now belongs to one user (its owner)
class AddUserToResources < ActiveRecord::Migration[8.1]
  def change
    # null: true for now, because the old test entries have no owner yet
    add_reference :resources, :user, null: true, foreign_key: true
  end
end
