class CreateApprovals < ActiveRecord::Migration[8.1]
  def change
    create_table :approvals do |t|
      t.references :expense, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :status
      t.string :reason
      t.datetime :acted_at

      t.timestamps
    end
  end
end
