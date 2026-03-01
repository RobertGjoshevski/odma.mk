# frozen_string_literal: true

class ProductsController < ApplicationController
  def boost
    @product = Current.user.products.find(params[:id])
    result = BoostProductService.call(user: Current.user, product: @product)
    if result.success?
      redirect_to dashboard_path, notice: "Product boosted for 48 hours."
    else
      redirect_to dashboard_path, alert: result.message
    end
  end
end
