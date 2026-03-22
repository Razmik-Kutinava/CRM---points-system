# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_03_22_125900) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "communication_logs", force: :cascade do |t|
    t.string "communication_type", limit: 50, null: false
    t.text "content"
    t.datetime "created_at", null: false
    t.integer "duration_minutes"
    t.string "email_from"
    t.string "email_subject", limit: 500
    t.string "email_to"
    t.bigint "lead_id", null: false
    t.datetime "occurred_at"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["communication_type"], name: "index_communication_logs_on_communication_type"
    t.index ["lead_id", "occurred_at"], name: "index_communication_logs_on_lead_and_occurred"
    t.index ["lead_id"], name: "index_communication_logs_on_lead_id"
    t.index ["occurred_at"], name: "index_communication_logs_on_occurred_at"
    t.index ["user_id"], name: "index_communication_logs_on_user_id"
  end

  create_table "lead_histories", force: :cascade do |t|
    t.text "comment"
    t.datetime "created_at", null: false
    t.string "event_type", limit: 100, null: false
    t.string "field_name"
    t.string "ip_address", limit: 100
    t.bigint "lead_id", null: false
    t.text "new_value"
    t.text "old_value"
    t.datetime "updated_at", null: false
    t.string "user_agent", limit: 500
    t.bigint "user_id", null: false
    t.index ["created_at"], name: "index_lead_histories_on_created_at"
    t.index ["event_type"], name: "index_lead_histories_on_event_type"
    t.index ["lead_id", "created_at"], name: "index_lead_histories_on_lead_and_created"
    t.index ["lead_id"], name: "index_lead_histories_on_lead_id"
    t.index ["user_id", "created_at"], name: "index_lead_histories_on_user_and_created"
    t.index ["user_id"], name: "index_lead_histories_on_user_id"
  end

  create_table "leads", force: :cascade do |t|
    t.string "abcd_classification", limit: 1
    t.date "actual_payment_date"
    t.decimal "amount", precision: 15, scale: 2, null: false
    t.boolean "assortment_agreed", default: false
    t.string "bitrix_link", limit: 500
    t.string "budget_period", limit: 100
    t.integer "close_probability", default: 10
    t.string "company", null: false
    t.text "competitors"
    t.boolean "contract_sent", default: false
    t.boolean "contract_signed", default: false
    t.boolean "contract_signed_doc", default: false
    t.datetime "created_at", null: false
    t.integer "days_in_current_status", default: 0
    t.date "deal_closed_date"
    t.date "deal_created_date"
    t.integer "deal_cycle_days"
    t.date "expected_payment_date"
    t.string "failure_reason"
    t.boolean "invoice_issued", default: false
    t.boolean "is_repeat_sale", default: false
    t.boolean "kp_sent", default: false
    t.text "kpi_text"
    t.datetime "last_activity_at"
    t.boolean "license_shipped", default: false
    t.string "lpr", null: false
    t.boolean "lpr_established", default: false
    t.date "next_date"
    t.text "next_step"
    t.bigint "original_lead_id"
    t.decimal "paid_amount", precision: 15, scale: 2, default: "0.0"
    t.boolean "payment_terms_agreed", default: false
    t.integer "postpone_count", default: 0
    t.boolean "presentation_sent", default: false
    t.boolean "price_agreed", default: false
    t.string "priority", limit: 50, default: "low"
    t.boolean "rebate_agreed", default: false
    t.bigint "responsible_id", null: false
    t.integer "score", default: 0
    t.boolean "security_passed", default: false
    t.string "source"
    t.string "status", default: "Новый лид", null: false
    t.datetime "status_changed_at"
    t.boolean "terms_agreed", default: false
    t.datetime "updated_at", null: false
    t.text "what_we_deliver"
    t.index ["abcd_classification"], name: "index_leads_on_abcd_classification"
    t.index ["expected_payment_date"], name: "index_leads_on_expected_payment_date"
    t.index ["last_activity_at"], name: "index_leads_on_last_activity_at"
    t.index ["next_date"], name: "index_leads_on_next_date"
    t.index ["original_lead_id"], name: "index_leads_on_original_lead_id"
    t.index ["priority"], name: "index_leads_on_priority"
    t.index ["responsible_id", "status"], name: "index_leads_on_responsible_and_status"
    t.index ["responsible_id"], name: "index_leads_on_responsible_id"
    t.index ["score", "priority"], name: "index_leads_on_score_and_priority"
    t.index ["score"], name: "index_leads_on_score"
    t.index ["source"], name: "index_leads_on_source"
    t.index ["status"], name: "index_leads_on_status"
  end

  create_table "notifications", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "lead_id"
    t.text "message"
    t.jsonb "metadata", default: {}, null: false
    t.string "notification_type", limit: 100, null: false
    t.string "priority", limit: 50, default: "medium"
    t.boolean "read", default: false, null: false
    t.datetime "read_at"
    t.bigint "task_id"
    t.string "title", limit: 500, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["created_at"], name: "index_notifications_on_created_at"
    t.index ["lead_id"], name: "index_notifications_on_lead_id"
    t.index ["notification_type"], name: "index_notifications_on_notification_type"
    t.index ["task_id"], name: "index_notifications_on_task_id"
    t.index ["user_id", "created_at"], name: "index_notifications_on_user_and_created"
    t.index ["user_id", "read"], name: "index_notifications_on_user_and_read"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "postpone_histories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "lead_id", null: false
    t.date "new_date", null: false
    t.date "old_date", null: false
    t.integer "postpone_number"
    t.text "reason"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["lead_id", "created_at"], name: "index_postpone_histories_on_lead_and_created"
    t.index ["lead_id"], name: "index_postpone_histories_on_lead_id"
    t.index ["postpone_number"], name: "index_postpone_histories_on_postpone_number"
    t.index ["user_id"], name: "index_postpone_histories_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.jsonb "close_probabilities", default: {"Новый лид" => 10, "Отгружено" => 100, "Счет оплачен" => 100, "КП отправлено" => 20, "Согласие на КП" => 40, "Договор подписан" => 70, "Договор отправлен" => 60, "Повторная продажа" => 50}, null: false
    t.datetime "created_at", null: false
    t.jsonb "cross_sell_rules", default: {}, null: false
    t.jsonb "notification_settings", default: {"mop_daily_digest" => true, "rop_weekly_digest" => true, "escalation_notifications" => true}, null: false
    t.jsonb "sla_rules", default: {"max_days_in_status" => 10, "required_comment_after_days" => 10, "max_postpones_before_escalation" => 3, "max_days_overdue_before_escalation" => 7}, null: false
    t.datetime "updated_at", null: false
    t.jsonb "weights", default: {"sb" => 12, "lpr" => 5, "price" => 12, "terms" => 10, "abcd_a" => 1.5, "abcd_b" => 1.2, "abcd_c" => 1.0, "abcd_d" => 0.5, "assort" => 8, "rebate" => 8, "invoice" => 10, "avg_check" => 100000, "next_date" => 8, "next_step" => 15, "pay_terms" => 10, "scale_coef" => 0.1, "status_paid" => 30, "status_kp_sent" => 5, "status_shipped" => 25, "contract_signed" => 20, "penalty_per_day" => 2, "status_kp_agreed" => 10, "status_repeat_sale" => 20, "money_bonus_percent" => 30, "penalty_stuck_status" => 10, "status_contract_sent" => 15, "status_contract_signed" => 20}, null: false
  end

  create_table "tasks", force: :cascade do |t|
    t.bigint "assigned_to_id", null: false
    t.datetime "completed_at"
    t.text "completion_comment"
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.date "deadline"
    t.text "description"
    t.bigint "lead_id"
    t.integer "priority", default: 1
    t.string "status", limit: 50, default: "open"
    t.string "title", limit: 500, null: false
    t.datetime "updated_at", null: false
    t.index ["assigned_to_id", "status"], name: "index_tasks_on_assigned_and_status"
    t.index ["assigned_to_id"], name: "index_tasks_on_assigned_to_id"
    t.index ["created_by_id"], name: "index_tasks_on_created_by_id"
    t.index ["deadline"], name: "index_tasks_on_deadline"
    t.index ["lead_id"], name: "index_tasks_on_lead_id"
    t.index ["status"], name: "index_tasks_on_status"
  end

  create_table "users", force: :cascade do |t|
    t.integer "active_leads_count", default: 0
    t.decimal "average_deal_cycle_days", precision: 8, scale: 2
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", null: false
    t.string "encrypted_password", null: false
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.decimal "monthly_revenue_plan", precision: 15, scale: 2, default: "0.0"
    t.string "name", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  create_table "versions", force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.text "object"
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "communication_logs", "leads", on_delete: :cascade
  add_foreign_key "communication_logs", "users"
  add_foreign_key "lead_histories", "leads", on_delete: :cascade
  add_foreign_key "lead_histories", "users"
  add_foreign_key "leads", "leads", column: "original_lead_id"
  add_foreign_key "leads", "users", column: "responsible_id"
  add_foreign_key "notifications", "leads", on_delete: :cascade
  add_foreign_key "notifications", "tasks", on_delete: :cascade
  add_foreign_key "notifications", "users", on_delete: :cascade
  add_foreign_key "postpone_histories", "leads", on_delete: :cascade
  add_foreign_key "postpone_histories", "users"
  add_foreign_key "tasks", "leads", on_delete: :cascade
  add_foreign_key "tasks", "users", column: "assigned_to_id"
  add_foreign_key "tasks", "users", column: "created_by_id"
end
