# frozen_string_literal: true

class CreatePostponeHistories < ActiveRecord::Migration[8.1]
  def change
    create_table :postpone_histories do |t|
      t.references :lead, null: false, foreign_key: { on_delete: :cascade }
      t.references :user, null: false, foreign_key: true

      t.date :old_date, null: false
      t.date :new_date, null: false
      t.text :reason
      t.integer :postpone_number

      t.timestamps
    end

    add_index :postpone_histories, %i[lead_id created_at], name: "index_postpone_histories_on_lead_and_created"
    add_index :postpone_histories, :postpone_number
  end
end
