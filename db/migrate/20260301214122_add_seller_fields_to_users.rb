class AddSellerFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :store_name, :string
    add_column :users, :instagram_handle, :string
    add_column :users, :tier, :integer, default: 0, null: false
    add_column :users, :featured_credits, :integer, default: 0, null: false
  end
end
