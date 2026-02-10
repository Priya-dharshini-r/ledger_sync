class Expense < ApplicationRecord
  belongs_to :team
  belongs_to :creator, class_name: "User"

  has_many :approvals, dependent: :destroy
  has_many :audit_logs, as: :auditable, dependent: :destroy

  STATUSES = %w[
    draft
    submitted
    approved
    rejected
    reimbursed
    pending_review
  ].freeze

  CATEGORIES = %w[
    travel
    meals
    office_supplies
    entertainment
    other
  ].freeze

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :description, presence: true
  validates :expense_date, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :category, inclusion: { in: CATEGORIES }, allow_nil: true

  before_validation :set_default_status, on: :create

  scope :drafts, -> { where(status: "draft") }
  scope :submitted, -> { where(status: "submitted") }
  scope :approved, -> { where(status: "approved") }
  scope :pending_review, -> { where(status: "pending_review") }

  after_create_commit -> {
    RealtimeService.expense_updated(self, event: "expense_created")
  }

  after_update_commit -> {
    RealtimeService.expense_updated(self, event: "expense_updated")
  }

  def submit!(actor:)
    ensure_status!("draft")

    update!(
      status: "submitted",
      submitted_at: Time.current
    )

    audit!(:submit, actor)
  end

  def approve!(actor:)
    ensure_status!("submitted")
    prevent_self_approval!(actor)

    transaction do
      update!(
        status: "approved",
        approved_at: Time.current
      )

      approvals.create!(
        user: actor,
        status: "approved",
        acted_at: Time.current
      )
    end

    audit!(:approve, actor)
  end

  def reject!(actor:, reason: nil)
    ensure_status!("submitted")
    prevent_self_approval!(actor)

    transaction do
      update!(status: "rejected")

      approvals.create!(
        user: actor,
        status: "rejected",
        reason: reason,
        acted_at: Time.current
      )
    end

    audit!(:reject, actor, { reason: reason })
  end

  def reimburse!(actor:)
    ensure_status!("approved")

    update!(
      status: "reimbursed",
      reimbursed_at: Time.current
    )

    audit!(:reimburse, actor)
  end

  def editable?
    status == "draft"
  end

  private

  def set_default_status
    self.status ||= "draft"
  end

  def ensure_status!(expected)
    return if status == expected

    raise InvalidTransitionError,
          "Invalid transition from #{status} (expected #{expected})"
  end

  def prevent_self_approval!(actor)
    return unless creator_id == actor.id

    raise InvalidTransitionError,
          "You cannot approve or reject your own expense"
  end

  def audit!(action, actor, metadata = {})
    AuditService.log(
      user: actor,
      record: self,
      action: action,
      metadata: metadata.merge(
        status: status,
        amount: amount
      )
    )
  end
end
