class RealtimeService
  def self.expense_updated(expense, event:)
    TeamChannel.broadcast_to(
      expense.team,
      {
        type: event,
        expense: {
          id: expense.id,
          amount: expense.amount,
          status: expense.status,
          lock_version: expense.lock_version,
          updated_at: expense.updated_at
        }
      }
    )
  end
end
