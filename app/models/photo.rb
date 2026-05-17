class Photo < ApplicationRecord
  acts_as_tenant :organisation, through: :service

  belongs_to :service
  has_one_attached :image

  enum :status, { pending: 0, queued: 1, analysing: 2, done: 3, error: 4 }, default: :pending

  after_save :compute_accuracy_delta, if: -> { saved_change_to_manual_count? || saved_change_to_ai_count? }

  delegate :organisation, to: :service

  private

  def compute_accuracy_delta
    return unless ai_count.present? && manual_count.present? && manual_count.nonzero?

    update_column(:accuracy_delta, ((ai_count - manual_count).abs.to_f / manual_count * 100).round(1))
  end
end
