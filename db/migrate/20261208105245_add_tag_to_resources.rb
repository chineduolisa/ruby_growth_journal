# MIGRATION – each entry remembers the tag name it was written under
class AddTagToResources < ActiveRecord::Migration[8.1]
  def up
    add_column :resources, :tag, :string
    # Existing entries get their original life area name as their tag
    execute "UPDATE resources SET tag = assignment WHERE tag IS NULL"
  end

  def down
    remove_column :resources, :tag
  end
end
