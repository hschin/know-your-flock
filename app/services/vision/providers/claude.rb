module Vision
  module Providers
    # Supported models: claude-sonnet-4-6, claude-opus-4-7, claude-haiku-4-5-20251001
    class Claude < Vision::Base
      API_URL = "https://api.anthropic.com/v1/messages"
      DEFAULT_MODEL = "claude-sonnet-4-6"

      def analyse(image_blob)
        model = @config.vision_model_name.presence || DEFAULT_MODEL
        api_key = @config.api_key

        raise Vision::ProviderError, "Claude API key is not configured" if api_key.blank?

        image_data = Base64.strict_encode64(image_blob.download)
        media_type = image_blob.content_type

        conn = Faraday.new do |f|
          f.options.timeout = 60
          f.adapter Faraday.default_adapter
        end

        response = conn.post(API_URL) do |req|
          req.headers["x-api-key"] = api_key
          req.headers["anthropic-version"] = "2023-06-01"
          req.headers["content-type"] = "application/json"
          req.body = {
            model: model,
            max_tokens: 512,
            messages: [
              {
                role: "user",
                content: [
                  {
                    type: "image",
                    source: { type: "base64", media_type: media_type, data: image_data }
                  },
                  { type: "text", text: structured_counting_prompt }
                ]
              }
            ]
          }.to_json
        end

        body = JSON.parse(response.body)

        unless response.status == 200
          raise Vision::ProviderError, "Claude API error #{response.status}: #{body.dig("error", "message")}"
        end

        text = body.dig("content", 0, "text").to_s
        parse_result(text)
      rescue JSON::ParserError => e
        raise Vision::ProviderError, "Failed to parse Claude response: #{e.message}"
      rescue Faraday::Error => e
        raise Vision::ProviderError, "HTTP error calling Claude: #{e.message}"
      end

      private

      def parse_result(text)
        data = JSON.parse(text)
        count = data["count"]
        raise Vision::ProviderError, "Response missing 'count' key" unless count.is_a?(Integer)

        Vision::Result.new(count: count, reasoning: data["reasoning"].to_s.presence)
      rescue JSON::ParserError
        raise Vision::ProviderError, "Claude did not return valid JSON: #{text.truncate(200)}"
      end
    end
  end
end
