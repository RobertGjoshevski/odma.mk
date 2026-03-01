# frozen_string_literal: true

module Instagram
  class FetchMediaService
    API_BASE = "https://graph.instagram.com"
    API_VERSION = "v21.0"
    FIELDS = %w[id caption media_url media_type permalink].freeze

    Result = Data.define(:posts, :error)

    def self.call(user:)
      new(user: user).call
    end

    def initialize(user:)
      @user = user
    end

    def call
      return Result.new(posts: [], error: "No Instagram token") if @user.instagram_token.blank?

      response = fetch_media
      return Result.new(posts: [], error: "API error: #{response[:error]}") if response[:error]

      posts = response[:data].to_a.filter_map do |item|
        next unless item["media_type"] == "IMAGE" || item["media_url"].present?
        {
          id: item["id"],
          caption: item["caption"].to_s.strip,
          media_url: item["media_url"],
          permalink: item["permalink"]
        }
      end
      Result.new(posts: posts, error: nil)
    end

    private

    def fetch_media
      uri = URI("#{API_BASE}/#{API_VERSION}/me/media")
      uri.query = URI.encode_www_form(
        fields: FIELDS.join(","),
        access_token: @user.instagram_token,
        limit: 25
      )
      req = Net::HTTP::Get.new(uri)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      res = http.request(req)
      body = JSON.parse(res.body)
      if res.is_a?(Net::HTTPOK)
        { data: body["data"], error: nil }
      else
        { data: nil, error: body["error"]&.dig("message") || res.code }
      end
    rescue JSON::ParserError, Net::OpenTimeout, SocketError => e
      { data: nil, error: e.message }
    end
  end
end
