class Organisation < ApplicationRecord
  has_one :vision_provider_config, dependent: :destroy
  has_many :services, dependent: :destroy
  has_many :users, dependent: :destroy

  validates :name, presence: true
end
