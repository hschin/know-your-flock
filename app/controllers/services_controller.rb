class ServicesController < ApplicationController
  before_action :set_service, only: [ :show, :edit, :update, :destroy ]

  def index
    @services = Service.order(service_date: :desc)
  end

  def show
    @photos = @service.photos.order(:created_at)
  end

  def new
    @service = Service.new
  end

  def create
    @service = Service.new(service_params)
    @service.organisation = current_user.organisation

    if @service.save
      redirect_to @service, notice: "Service created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @service.update(service_params)
      redirect_to @service, notice: "Service updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @service.destroy
    redirect_to services_path, notice: "Service deleted."
  end

  private

  def set_service
    @service = Service.find(params[:id])
  end

  def service_params
    params.require(:service).permit(:name, :service_date, :notes)
  end
end
