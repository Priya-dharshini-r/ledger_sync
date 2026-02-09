class TeamsController < ApplicationController
  def create
    team = Team.create!(name: params[:name])
    team.team_memberships.create!(
      user: current_user,
      role: :admin
    )
    render json: team, status: :created
  end

  def index
    render json: current_user.teams
  end
end
