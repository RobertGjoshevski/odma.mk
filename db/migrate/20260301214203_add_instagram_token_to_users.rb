class AddInstagramTokenToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :instagram_token, :string
  end
end
