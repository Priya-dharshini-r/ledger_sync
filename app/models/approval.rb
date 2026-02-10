class Approval < ApplicationRecord
  belongs_to :expense
  belongs_to :user

  STATUSES = %w[approved rejected].freeze

  validates :status, inclusion: { in: STATUSES }
  validates :acted_at, presence: true
end
