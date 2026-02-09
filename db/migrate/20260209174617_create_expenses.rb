class CreateExpenses < ActiveRecord::Migration[8.1]
  def change
    create_table :expenses do |t|
      t.references :team, null: false, foreign_key: true
      t.bigint :creator_id
      t.decimal :amount
      t.string :description
      t.date :expense_date
      t.string :category
      t.string :status
      t.datetime :submitted_at
      t.datetime :approved_at
      t.datetime :reimbursed_at

      t.timestamps
    end
  end
end
