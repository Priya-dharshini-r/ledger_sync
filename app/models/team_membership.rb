class TeamMembership < ApplicationRecord
  belongs_to :user
  belongs_to :team
  
  ROLES = %w[admin approver creator viewer].freeze
  
  validates :role, presence: true, inclusion: { in: ROLES }
  validates :user_id, uniqueness: { scope: :team_id }
  
  scope :admins, -> { where(role: 'admin') }
  scope :approvers, -> { where(role: 'approver') }

  def admin?
    role == 'admin'
  end

  def approver?
    role == 'approver'
  end

  def viewer?
    role == 'viewer'
  end

  def can_approve?
    admin? || approver?
  end
end
