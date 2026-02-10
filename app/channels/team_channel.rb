class TeamChannel < ApplicationCable::Channel
  def subscribed
    team = Team.find(params[:team_id])
    reject unless team.users.exists?(current_user.id)

    stream_for team
  end

  def unsubscribed
    # cleanup
  end
end
