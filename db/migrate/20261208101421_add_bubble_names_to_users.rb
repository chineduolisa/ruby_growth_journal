# MIGRATION – each user's own bubble names + whether they've done the welcome setup
class AddBubbleNamesToUsers < ActiveRecord::Migration[8.1]
  def change
    # e.g. { "Wellbeing" => "Faith" }. Empty = use the original names
    add_column :users, :area_labels, :jsonb, default: {}, null: false
    # false until the user has seen the "Set up your compass" page
    add_column :users, :set_up, :boolean, default: false, null: false
  end
end
