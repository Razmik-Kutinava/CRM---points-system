# frozen_string_literal: true

class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.references :lead, foreign_key: { on_delete: :cascade }
      t.references :assigned_to, null: false, foreign_key: { to_table: :users }
      t.references :created_by, null: false, foreign_key: { to_table: :users }

      t.string :title, limit: 500, null: false
      t.text :description
      t.date :deadline
      t.string :status, limit: 50, default: "open"
      t.integer :priority, default: 1

      t.datetime :completed_at
      t.text :completion_comment

      t.timestamps
    end

    # assigned_to_id / created_by_id: индексы уже от t.references
    add_index :tasks, :status
    add_index :tasks, :deadline
    add_index :tasks, %i[assigned_to_id status], name: "index_tasks_on_assigned_and_status"
  end
end
