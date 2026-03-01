# frozen_string_literal: true

class MarketplaceController < ApplicationController
  allow_unauthenticated_access only: %i[ index show ]

  def index
    @products = Product.active.order(Arel.sql("featured_until DESC NULLS LAST, created_at DESC"))
  end

  def show
    @product = Product.active.find(params[:id])
  end
end
