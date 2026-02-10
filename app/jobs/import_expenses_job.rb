class ImportExpensesJob < ApplicationJob
  queue_as :default

  def perform(team_id, user_id)
    team = Team.find(team_id)
    user = User.find(user_id)

    fake_transactions.each do |tx|
      expense = team.expenses.create!(
        creator: user,
        amount: tx[:amount],
        description: tx[:description],
        expense_date: tx[:date],
        category: tx[:category],
        status: "pending_review"
      )

      AuditLog.create!(
        auditable: expense,
        user: user,
        action: "import",
        changes: tx
      )

      RealtimeService.expense_updated(
        expense,
        event: "expense_imported"
      )
    end
  end

  private

  def fake_transactions
    [
      {
        amount: 1200,
        description: "Uber ride",
        date: Date.today - 2,
        category: "travel"
      },
      {
        amount: 800,
        description: "Lunch meeting",
        date: Date.today - 1,
        category: "meals"
      }
    ]
  end
end
