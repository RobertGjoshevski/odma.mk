# frozen_string_literal: true

class BoostProductService
  BOOST_DURATION = 48.hours

  Result = Data.define(:success?, :message)

  def self.call(user:, product:)
    new(user: user, product: product).call
  end

  def initialize(user:, product:)
    @user = user
    @product = product
  end

  def call
    return Result.new(success?: false, message: "Not enough credits.") if @user.featured_credits < 1
    return Result.new(success?: false, message: "Product not found.") unless @product.user_id == @user.id

    ActiveRecord::Base.transaction do
      @user.decrement!(:featured_credits)
      @product.update!(featured_until: BOOST_DURATION.from_now)
    end
    Result.new(success?: true, message: nil)
  rescue ActiveRecord::RecordInvalid => e
    Result.new(success?: false, message: e.message)
  end
end
