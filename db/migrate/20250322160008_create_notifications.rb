# frozen_string_literal: true

class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: { to_table: :users, on_delete: :cascade }
      t.references :lead, foreign_key: { on_delete: :cascade }
      t.references :task, foreign_key: { on_delete: :cascade }

      t.string :notification_type, limit: 100, null: false
      t.string :title, limit: 500, null: false
      t.text :message
      t.string :priority, limit: 50, default: "medium"

      t.boolean :read, default: false, null: false
      t.datetime :read_at

      t.jsonb :metadata, default: {}, null: false

      t.timestamps
    end

    add_index :notifications, %i[user_id read], name: "index_notifications_on_user_and_read"
    add_index :notifications, :notification_type
    add_index :notifications, :created_at
    add_index :notifications, %i[user_id created_at], name: "index_notifications_on_user_and_created"
  end
end
