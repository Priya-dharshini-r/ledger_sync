class ExpensesController < ApplicationController
  before_action :set_team
  before_action :set_expense, only: %i[show update submit approve reject  audit_trail]
  
  # GET /teams/:team_id/expenses
  def index
    render json: @team.expenses
  end

  # GET /teams/:team_id/expenses/:id
  def show
    render json: @expense
  end

  # POST /teams/:team_id/expenses
  def create
    expense = @team.expenses.create!(
      expense_params.merge(
        creator: current_user
      )
    )

    render json: expense, status: :created
  end

  # PUT /teams/:team_id/expenses/:id
  def update
    unless @expense.editable?
      return render json: { error: 'Only draft expenses can be updated' },
                    status: :unprocessable_entity
    end

    @expense.update!(expense_params)
    render json: @expense
  end

  # POST /teams/:team_id/expenses/:id/submit
  def submit
    @expense.submit!(actor: current_user)
    render json: @expense
  end

  # POST /teams/:team_id/expenses/:id/approve
  def approve
    authorize_approval!
    @expense.approve!(actor: current_user)
    render json: @expense
  end

  # POST /teams/:team_id/expenses/:id/reject
  def reject
    authorize_approval!
    
    @expense.reject!(
      actor: current_user,
      reason: params[:reason]
    )
    render json: @expense
  end

  # GET /teams/:team_id/expenses/:id/audit_trail
  def audit_trail
    logs = @expense.audit_logs
                  .includes(:user)
                  .order(created_at: :asc)

    render json: logs.map { |log|
      {
        action: log.action,
        user: log.user.email,
        metadata: log.metadata,
        timestamp: log.created_at
      }
    }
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
    membership = TeamMembership.find_by(
        user: current_user,
        team: @team
    )
    unless membership&.can_approve?
        render json: { error: 'Not authorized to approve expenses' },
            status: :forbidden
    end
  end
end
