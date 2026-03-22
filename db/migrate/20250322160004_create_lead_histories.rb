# frozen_string_literal: true

class CreateLeadHistories < ActiveRecord::Migration[8.1]
  def change
    create_table :lead_histories do |t|
      t.references :lead, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, null: false, foreign_key: true

      t.string :event_type, limit: 100, null: false
      t.string :field_name
      t.text :old_value
      t.text :new_value
      t.text :comment

      t.string :ip_address, limit: 100
      t.string :user_agent, limit: 500

      t.timestamps
    end

    add_index :lead_histories, %i[lead_id created_at], name: "index_lead_histories_on_lead_and_created"
    add_index :lead_histories, %i[user_id created_at], name: "index_lead_histories_on_user_and_created"
    add_index :lead_histories, :event_type
    add_index :lead_histories, :created_at
  end
end
