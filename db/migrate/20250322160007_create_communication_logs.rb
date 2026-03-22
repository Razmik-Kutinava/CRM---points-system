# frozen_string_literal: true

class CreateCommunicationLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :communication_logs do |t|
      t.references :lead, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, null: false, foreign_key: true

      t.string :communication_type, limit: 50, null: false
      t.text :content
      t.datetime :occurred_at
      t.integer :duration_minutes

      t.string :email_subject, limit: 500
      t.string :email_from
      t.string :email_to

      t.timestamps
    end

    add_index :communication_logs, %i[lead_id occurred_at], name: "index_communication_logs_on_lead_and_occurred"
    add_index :communication_logs, :communication_type
    add_index :communication_logs, :occurred_at
  end
end
