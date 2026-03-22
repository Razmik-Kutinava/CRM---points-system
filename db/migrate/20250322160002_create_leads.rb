# frozen_string_literal: true

class CreateLeads < ActiveRecord::Migration[8.1]
  def change
    create_table :leads do |t|
      t.string :company, null: false
      t.string :lpr, null: false
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.string :status, null: false, default: "Новый лид"
      t.references :responsible, null: false, foreign_key: { to_table: :users }

      t.text :next_step
      t.date :next_date

      t.decimal :paid_amount, precision: 15, scale: 2, default: 0
      t.date :expected_payment_date
      t.date :actual_payment_date

      t.boolean :lpr_established, default: false
      t.boolean :assortment_agreed, default: false
      t.boolean :price_agreed, default: false
      t.boolean :terms_agreed, default: false
      t.boolean :payment_terms_agreed, default: false
      t.boolean :security_passed, default: false
      t.boolean :rebate_agreed, default: false
      t.boolean :contract_signed, default: false
      t.boolean :invoice_issued, default: false

      t.boolean :presentation_sent, default: false
      t.boolean :kp_sent, default: false
      t.boolean :contract_sent, default: false
      t.boolean :contract_signed_doc, default: false
      t.boolean :license_shipped, default: false

      t.integer :score, default: 0
      t.string :priority, limit: 50, default: "low"

      t.integer :postpone_count, default: 0
      t.integer :days_in_current_status, default: 0
      t.datetime :status_changed_at
      t.datetime :last_activity_at

      t.string :abcd_classification, limit: 1
      t.text :competitors
      t.string :source
      t.string :failure_reason
      t.text :kpi_text
      t.text :what_we_deliver
      t.string :bitrix_link, limit: 500
      t.string :budget_period, limit: 100

      t.boolean :is_repeat_sale, default: false
      t.references :original_lead, foreign_key: { to_table: :leads }

      t.date :deal_created_date
      t.date :deal_closed_date
      t.integer :deal_cycle_days

      t.integer :close_probability, default: 10

      t.timestamps
    end

    add_index :leads, :status
    add_index :leads, :priority
    add_index :leads, :score
    add_index :leads, :next_date
    add_index :leads, :expected_payment_date
    add_index :leads, :last_activity_at
    add_index :leads, :abcd_classification
    add_index :leads, :source
    add_index :leads, %i[responsible_id status], name: "index_leads_on_responsible_and_status"
    add_index :leads, %i[score priority], name: "index_leads_on_score_and_priority"
  end
end
