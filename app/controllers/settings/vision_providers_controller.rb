module Settings
  class VisionProvidersController < ApplicationController
    def edit
      @config = current_user.organisation.vision_provider_config ||
        current_user.organisation.build_vision_provider_config
    end

    def update
      @config = current_user.organisation.vision_provider_config ||
        current_user.organisation.build_vision_provider_config

      attrs = vision_provider_params

      # Only update API key if a new one was submitted
      attrs.delete(:api_key) if attrs[:api_key].blank?

      if @config.update(attrs)
        redirect_to edit_settings_vision_provider_path, notice: "Vision provider settings saved."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def vision_provider_params
      params.require(:vision_provider_config).permit(:provider, :api_key, :vision_model_name, :endpoint_url, :active)
    end
  end
end
