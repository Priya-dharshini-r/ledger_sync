class ImportsController < ApplicationController
  before_action :set_team

  def create
    ImportExpensesJob.perform_later(@team.id, current_user.id)

    render json: {
      message: "Import started"
    }, status: :accepted
  end

  private

  def set_team
    @team = current_user.teams.find(params[:team_id])
  end
end
