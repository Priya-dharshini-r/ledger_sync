class User < ApplicationRecord
    has_secure_password
    
    has_many :team_memberships, dependent: :destroy
    has_many :teams, through: :team_memberships
    has_many :approvals, dependent: :nullify
    
    validates :email, presence: true, uniqueness: true
end
