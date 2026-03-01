class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.integer :price, null: false
      t.string :category
      t.string :status, null: false, default: "draft"
      t.datetime :featured_until
      t.string :instagram_post_id

      t.timestamps
    end

    add_index :products, :status
    add_index :products, :featured_until
    add_index :products, [ :user_id, :instagram_post_id ], unique: true, where: "instagram_post_id IS NOT NULL AND instagram_post_id != ''"
  end
end
