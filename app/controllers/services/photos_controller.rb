module Services
  class PhotosController < ApplicationController
    before_action :set_service

    def create
      photos = []

      Array(params[:photos]).each do |file|
        photo = @service.photos.build
        photo.image.attach(file)
        photo.status = :queued

        if photo.save
          AnalysePhotoJob.perform_later(photo.id)
          photos << photo
        end
      end

      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: photos.map { |photo|
            turbo_stream.append("photo_list",
              partial: "services/photos/photo_row",
              locals: { photo: photo })
          }
        end
        format.html { redirect_to @service }
      end
    end

    def update
      @photo = @service.photos.find(params[:id])

      if @photo.update(photo_params)
        respond_to do |format|
          format.turbo_stream do
            render turbo_stream: [
              turbo_stream.replace("photo_#{@photo.id}",
                partial: "services/photos/photo_row",
                locals: { photo: @photo }),
              turbo_stream.replace("service_totals_#{@service.id}",
                partial: "services/totals",
                locals: { service: @service })
            ]
          end
          format.html { redirect_to @service }
        end
      else
        render json: { errors: @photo.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def set_service
      @service = Service.find(params[:service_id])
    end

    def photo_params
      params.require(:photo).permit(:manual_count)
    end
  end
end
