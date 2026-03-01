# frozen_string_literal: true

module Products
  class ParseCaptionWithAiService
    OPENROUTER_URL = "https://openrouter.ai/api/v1/chat/completions"
    DEFAULT_MODEL = "google/gemini-2.0-flash-001"

    Result = Data.define(:name, :price, :category, :description, :error)

    def self.call(caption:)
      new(caption: caption).call
    end

    def initialize(caption:)
      @caption = caption.to_s.strip
    end

    def call
      return Result.new(name: nil, price: nil, category: nil, description: nil, error: "Missing API key") if api_key.blank?
      return Result.new(name: nil, price: nil, category: nil, description: nil, error: "Empty caption") if @caption.blank?

      response = call_openrouter
      return Result.new(name: nil, price: nil, category: nil, description: nil, error: response[:error]) if response[:error]

      parse_response(response[:content])
    end

    private

    def api_key
      ENV["OPENROUTER_API_KEY"]
    end

    def model
      ENV.fetch("OPENROUTER_MODEL", DEFAULT_MODEL)
    end

    def call_openrouter
      uri = URI(OPENROUTER_URL)
      req = Net::HTTP::Post.new(uri)
      req["Content-Type"] = "application/json"
      req["Authorization"] = "Bearer #{api_key}"
      req.body = {
        model: model,
        messages: [
          {
            role: "user",
            content: prompt
          }
        ],
        response_format: { type: "json_object" }
      }.to_json

      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      http.read_timeout = 30
      res = http.request(req)
      body = JSON.parse(res.body)

      if res.is_a?(Net::HTTPOK)
        content = body.dig("choices", 0, "message", "content")
        { content: content, error: nil }
      else
        { content: nil, error: body.dig("error", "message") || res.code }
      end
    rescue JSON::ParserError, Net::OpenTimeout, SocketError => e
      { content: nil, error: e.message }
    end

    def prompt
      <<~PROMPT
        You are parsing an Instagram product caption from Macedonia. Extract product details.
        The caption may be in Macedonian (Cyrillic or Latin) or mixed. Prices are in MKD (Denars).
        Common patterns: "1200 den", "1.200 mkd", "cena 1200", "Цена 1200 ден".

        Return ONLY a JSON object with these keys (no markdown, no explanation):
        - "name": string, product name/title
        - "price": integer, price in MKD (numbers only, no dots/commas in the value)
        - "category": string, product category (e.g. clothing, electronics)
        - "description": string, short description from caption (optional, can be empty string)

        Caption:
        #{@caption}
      PROMPT
    end

    def parse_response(content)
      return Result.new(name: nil, price: nil, category: nil, description: nil, error: "Empty AI response") if content.blank?

      data = JSON.parse(content)
      name = data["name"].to_s.strip.presence || "Untitled"
      price = data["price"].to_s.gsub(/[^\d]/, "").to_i
      price = 0 if price.negative?
      category = data["category"].to_s.strip.presence || "Other"
      description = data["description"].to_s.strip
      Result.new(name: name, price: price, category: category, description: description, error: nil)
    rescue JSON::ParserError => e
      Result.new(name: nil, price: nil, category: nil, description: nil, error: "Invalid JSON: #{e.message}")
    end
  end
end
