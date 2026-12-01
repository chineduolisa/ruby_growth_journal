class AddLinkToResources < ActiveRecord::Migration[8.1]
  def change
    add_column :resources, :link, :string
  end
end
