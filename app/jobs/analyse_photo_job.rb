class AnalysePhotoJob < ApplicationJob
  queue_as :vision

  def perform(photo_id)
    photo = Photo.find(photo_id)
    service = photo.service
    organisation = service.organisation

    photo.update!(status: :analysing)
    broadcast_photo(photo)

    provider = Vision::ProviderFactory.for(organisation)
    result = provider.analyse(photo.image.blob)

    photo.update!(
      ai_count: result.count,
      reasoning: result.reasoning,
      provider_used: "#{organisation.vision_provider_config.provider}/#{organisation.vision_provider_config.vision_model_name.presence || "default"}",
      status: :done
    )
  rescue Vision::ProviderError => e
    photo&.update!(status: :error, error_message: e.message)
  rescue => e
    photo&.update!(status: :error, error_message: "Unexpected error: #{e.class}: #{e.message}")
    raise
  ensure
    broadcast_photo(photo) if photo
    broadcast_service_totals(service) if service
  end

  private

  def broadcast_photo(photo)
    Turbo::StreamsChannel.broadcast_replace_to(
      "photo_#{photo.id}",
      target: "photo_#{photo.id}",
      partial: "services/photos/photo_row",
      locals: { photo: photo }
    )
  end

  def broadcast_service_totals(service)
    Turbo::StreamsChannel.broadcast_replace_to(
      "service_#{service.id}_totals",
      target: "service_totals_#{service.id}",
      partial: "services/totals",
      locals: { service: service }
    )
  end
end
