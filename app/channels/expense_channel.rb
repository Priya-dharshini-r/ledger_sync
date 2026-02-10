class ExpenseChannel < ApplicationCable::Channel
  def subscribed
    expense = Expense.find(params[:expense_id])
    stream_for expense
  end
end
