class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  stale_when_importmap_changes

  before_action :authenticate_user!
  before_action :set_tenant

  private

  def set_tenant
    ActsAsTenant.current_tenant = current_user.organisation if current_user
  end
end
