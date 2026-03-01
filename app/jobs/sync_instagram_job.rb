# frozen_string_literal: true

class SyncInstagramJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: :polynomially_longer, attempts: 5

  def perform(user_id:)
    user = User.find_by(id: user_id)
    return unless user

    if user.at_product_limit?
      Rails.logger.info "[SyncInstagramJob] User #{user_id} at product limit, skipping"
      return
    end

    result = Instagram::FetchMediaService.call(user: user)
    if result.error.present?
      Rails.logger.warn "[SyncInstagramJob] Fetch failed for user #{user_id}: #{result.error}"
      return
    end

    created = 0
    result.posts.each do |post|
      break if user.at_product_limit?

      next if user.products.exists?(instagram_post_id: post[:id])

      parse_result = Products::ParseCaptionWithAiService.call(caption: post[:caption])
      if parse_result.error.present?
        Rails.logger.warn "[SyncInstagramJob] Parse failed for post #{post[:id]}: #{parse_result.error}"
        next
      end

      product = user.products.new(
        name: parse_result.name,
        price: parse_result.price,
        category: parse_result.category,
        description: parse_result.description,
        instagram_post_id: post[:id],
        status: :draft
      )
      next unless product.save

      attach_image(product, post[:media_url])
      created += 1
    end

    Rails.logger.info "[SyncInstagramJob] User #{user_id}: created #{created} products"
  end

  private

  def attach_image(product, url)
    return if url.blank?

    uri = URI(url)
    response = Net::HTTP.get_response(uri)
    return unless response.is_a?(Net::HTTPOK)

    ext = File.extname(URI.parse(url).path).presence || ".jpg"
    product.main_image.attach(
      io: StringIO.new(response.body),
      filename: "instagram_#{product.instagram_post_id}#{ext}",
      content_type: response["content-type"].presence || "image/jpeg"
    )
  rescue SocketError, Net::OpenTimeout, Errno::ECONNREFUSED => e
    Rails.logger.warn "[SyncInstagramJob] Failed to attach image: #{e.message}"
  end
end
