# MIGRATION – the life areas each user wants on their compass (all 5 to start with)
class AddAreasToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :areas, :string, array: true,
               default: [ "Family and friends", "Wellbeing", "Health", "Money", "Work" ]
  end
end
