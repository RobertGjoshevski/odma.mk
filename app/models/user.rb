class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :products, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  TIER_FREE = 0
  TIER_BASIC = 1
  TIER_PRO = 2

  def free_tier?
    tier == TIER_FREE
  end

  def basic_tier?
    tier == TIER_BASIC
  end

  def pro_tier?
    tier == TIER_PRO
  end

  def product_limit
    case tier
    when TIER_PRO then Float::INFINITY
    when TIER_BASIC then 50
    else 10
    end
  end

  def at_product_limit?
    product_limit.finite? && products.count >= product_limit
  end
end
