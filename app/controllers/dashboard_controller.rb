# frozen_string_literal: true

class DashboardController < ApplicationController
  def index
    @products = Current.user.products.order(created_at: :desc)
  end

  def sync
    if Current.user.at_product_limit?
      redirect_to dashboard_path, alert: "You have reached your product limit. Upgrade to add more."
      return
    end

    if Current.user.instagram_token.blank?
      redirect_to dashboard_path, alert: "Connect your Instagram account first (add token in profile)."
      return
    end

    SyncInstagramJob.perform_later(user_id: Current.user.id)
    redirect_to dashboard_path, notice: "Sync started. New products will appear shortly."
  end
end
