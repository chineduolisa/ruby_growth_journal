# MIGRATION – is the entry text or a photo? Every existing entry becomes "text"
class AddKindToResources < ActiveRecord::Migration[8.1]
  def change
    add_column :resources, :kind, :string, default: "text", null: false
  end
end
