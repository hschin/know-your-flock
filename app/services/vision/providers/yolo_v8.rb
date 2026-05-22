module Vision
  module Providers
    # Self-hosted YOLOv8 people-detection server.
    #
    # Expected API contract:
    #   POST <endpoint_url>/predict   (multipart/form-data, field: "image")
    #   Response: { "count": <integer>, "boxes": [{ "x": f, "y": f, "w": f, "h": f, "confidence": f }] }
    class YoloV8 < Vision::Base
      def analyse(image_blob)
        unless @config.endpoint_url.present?
          raise Vision::ProviderError, "YOLOv8 self-hosted provider not yet configured — set an endpoint URL in Settings."
        end

        url = "#{@config.endpoint_url.chomp("/")}/predict"

        conn = Faraday.new do |f|
          f.request :multipart
          f.options.timeout = 60
          f.adapter Faraday.default_adapter
        end

        tmpfile = Tempfile.new(["photo", ".#{image_blob.filename.extension}"], binmode: true)
        tmpfile.write(image_blob.download)
        tmpfile.rewind

        response = conn.post(url, image: Faraday::FilePart.new(tmpfile, image_blob.content_type))

        body = JSON.parse(response.body)

        unless response.status == 200
          raise Vision::ProviderError, "YOLOv8 server error #{response.status}: #{body}"
        end

        count = body["count"]
        raise Vision::ProviderError, "YOLOv8 response missing 'count'" unless count.is_a?(Integer)

        Vision::Result.new(count: count, reasoning: nil)
      rescue JSON::ParserError => e
        raise Vision::ProviderError, "Failed to parse YOLOv8 response: #{e.message}"
      rescue Faraday::Error => e
        raise Vision::ProviderError, "HTTP error calling YOLOv8 endpoint: #{e.message}"
      ensure
        tmpfile&.close
        tmpfile&.unlink
      end
    end
  end
end
