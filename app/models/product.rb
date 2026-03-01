class Product < ApplicationRecord
  belongs_to :user
  has_one_attached :main_image

  enum :status, { draft: "draft", active: "active", sold: "sold" }, validate: true

  validates :name, presence: true
  validates :price, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :instagram_post_id, uniqueness: { scope: :user_id }, allow_blank: true
end
