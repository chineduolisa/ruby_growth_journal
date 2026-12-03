class AddReflectionAndAssignmentToResources < ActiveRecord::Migration[8.1]
  def change
    add_column :resources, :reflection, :text
    add_column :resources, :assignment, :string
  end
end
