class TeamChannel < ApplicationCable::Channel
  def subscribed
    team = Team.find(params[:team_id])
    stream_for team
  end
end