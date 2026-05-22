module Vision
  module Providers
    # Supported models: gpt-4o, gpt-4.1, gpt-4-turbo
    class OpenAI < Vision::Base
      DEFAULT_MODEL = "gpt-4o"

      def analyse(image_blob)
        api_key = @config.api_key
        raise Vision::ProviderError, "OpenAI API key is not configured" if api_key.blank?

        model = @config.vision_model_name.presence || DEFAULT_MODEL
        client = ::OpenAI::Client.new(access_token: api_key)

        image_data = Base64.strict_encode64(image_blob.download)
        media_type = image_blob.content_type
        data_url = "data:#{media_type};base64,#{image_data}"

        response = client.chat(
          parameters: {
            model: model,
            max_tokens: 512,
            messages: [
              {
                role: "user",
                content: [
                  { type: "image_url", image_url: { url: data_url } },
                  { type: "text", text: structured_counting_prompt }
                ]
              }
            ]
          }
        )

        text = response.dig("choices", 0, "message", "content").to_s
        parse_result(text)
      rescue ::OpenAI::Error => e
        raise Vision::ProviderError, "OpenAI API error: #{e.message}"
      end

      private

      def parse_result(text)
        data = JSON.parse(text)
        count = data["count"]
        raise Vision::ProviderError, "Response missing 'count' key" unless count.is_a?(Integer)

        Vision::Result.new(count: count, reasoning: data["reasoning"].to_s.presence)
      rescue JSON::ParserError
        raise Vision::ProviderError, "OpenAI did not return valid JSON: #{text.truncate(200)}"
      end
    end
  end
end
