class Service < ApplicationRecord
  acts_as_tenant :organisation

  belongs_to :organisation
  has_many :photos, dependent: :destroy

  validates :name, :service_date, presence: true

  def total_ai_count
    photos.done.sum(:ai_count)
  end

  def total_manual_count
    photos.where.not(manual_count: nil).sum(:manual_count)
  end

  def accuracy_status
    ai = total_ai_count
    manual = total_manual_count
    return :unknown if manual.zero? || ai.zero?

    delta = ((ai - manual).abs.to_f / manual * 100).round(1)
    if delta <= 5
      :good
    elsif delta <= 15
      :warning
    else
      :poor
    end
  end
end
