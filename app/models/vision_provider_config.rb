class VisionProviderConfig < ApplicationRecord
  belongs_to :organisation

  enum :provider, { claude: 0, openai: 1, yolov8: 2 }, default: :claude

  attr_encrypted :api_key, key: :encryption_key

  validates :provider, presence: true

  def display_api_key
    return "" if encrypted_api_key.blank?

    "••••••••" + api_key.to_s.last(4)
  rescue StandardError
    "••••••••"
  end

  private

  def encryption_key
    Rails.application.credentials.attr_encrypted_key ||
      raise("attr_encrypted_key not set in credentials")
  end
end
