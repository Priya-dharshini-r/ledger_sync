class ExpensesController < ApplicationController
  before_action :set_team
  before_action :set_expense, only: %i[
    show update submit approve reject audit_trail
  ]

  def index
    render json: @team.expenses.order(created_at: :desc)
  end

  def show
    render json: @expense
  end

  def create
    expense = @team.expenses.create!(
      expense_params.merge(creator: current_user)
    )

    render json: expense, status: :created
  end

  def update
    unless @expense.editable?
      return render json: { error: "Only draft expenses can be updated" },
                    status: :unprocessable_entity
    end

    @expense.update!(expense_params)
    render json: @expense
  end

  def submit
    @expense.submit!(actor: current_user)
    render json: @expense
  end

  def approve
    authorize_approval!
    @expense.approve!(actor: current_user)
    render json: @expense
  end

  def reject
    authorize_approval!
    @expense.reject!(actor: current_user, reason: params[:reason])
    render json: @expense
  end

  def audit_trail
    logs = @expense.audit_logs.includes(:user).order(:created_at)

    render json: logs.map { |log|
      {
        action: log.action,
        user: log.user.email,
        metadata: log.metadata,
        timestamp: log.created_at
      }
    }
  end

  def bulk_accept
    expenses = @team.expenses.pending_review.where(id: params[:expense_ids])
    expenses.each(&:accept_review!)
    render json: { accepted: expenses.size }
  end

  def bulk_reject
    expenses = @team.expenses.pending_review.where(id: params[:expense_ids])
    expenses.each(&:reject_review!)
    render json: { rejected: expenses.size }
  end

  private

  def set_team
    @team = current_user.teams.find(params[:team_id])
  end

  def set_expense
    @expense = @team.expenses.find(params[:id])
  end

  def expense_params
    params.permit(
      :amount,
      :description,
      :expense_date,
      :category,
      :lock_version
    )
  end

  def authorize_approval!
    membership = TeamMembership.find_by(user: current_user, team: @team)

    unless membership&.can_approve?
      render json: { error: "Not authorized to approve expenses" },
             status: :forbidden
      return
    end
  end
end
