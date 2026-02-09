class ChangeTeamMembershipRoleToString < ActiveRecord::Migration[8.1]
  def change
    remove_column :team_memberships, :role, :integer
    add_column :team_memberships, :role, :string, null: false
  end
end
