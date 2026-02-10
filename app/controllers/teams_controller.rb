class TeamsController < ApplicationController
  def create
    team = Team.create!(name: params[:name])

    TeamMembership.create!(
      team: team,
      user: current_user,
      role: :admin
    )

    render json: team, status: :created
  end

  def index
    teams = current_user.team_memberships.includes(:team).map do |membership|
      {
        id: membership.team.id,
        name: membership.team.name,
        role: membership.role
      }
    end

    render json: teams
  end
end
