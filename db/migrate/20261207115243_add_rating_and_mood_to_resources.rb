class AddRatingAndMoodToResources < ActiveRecord::Migration[8.1]
  def change
    add_column :resources, :rating, :integer
    add_column :resources, :mood, :string
  end
end
