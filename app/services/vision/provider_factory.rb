module Vision
  class ProviderFactory
    def self.for(organisation)
      config = organisation.vision_provider_config
      raise Vision::ProviderError, "No vision provider configured" unless config&.active?

      case config.provider
      when "claude"  then Providers::Claude.new(config)
      when "openai"  then Providers::OpenAI.new(config)
      when "yolov8"  then Providers::YoloV8.new(config)
      else raise Vision::ProviderError, "Unknown provider: #{config.provider}"
      end
    end
  end
end
