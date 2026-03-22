# frozen_string_literal: true

class RestructureSettingsWeightsToNested < ActiveRecord::Migration[8.1]
  def up
    say_with_time "restructuring settings.weights to nested JSON" do
      Setting.reset_column_information
      Setting.find_each do |row|
        w = row.weights.deep_stringify_keys
        next if w["status_weights"].is_a?(Hash)

        row.update_column(:weights, merge_flat_to_nested(w))
      end
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          "Nested weights cannot be losslessly reverted; restore from backup if needed"
  end

  private

  def merge_flat_to_nested(flat)
    status_weights = {
      "new_lead" => 0,
      "kp_sent" => flat.fetch("status_kp_sent", 5).to_i,
      "kp_agreed" => flat.fetch("status_kp_agreed", 10).to_i,
      "contract_sent" => flat.fetch("status_contract_sent", 15).to_i,
      "contract_signed" => flat.fetch("status_contract_signed", 20).to_i,
      "paid" => flat.fetch("status_paid", 30).to_i,
      "shipped" => flat.fetch("status_shipped", 25).to_i,
      "failed" => 0
    }

    approval_weights = {
      "lpr_established" => flat.fetch("lpr", 5).to_i,
      "assortment_agreed" => flat.fetch("assort", 8).to_i,
      "price_agreed" => flat.fetch("price", 12).to_i,
      "terms_agreed" => flat.fetch("terms", 10).to_i,
      "payment_terms_agreed" => flat.fetch("pay_terms", 10).to_i,
      "security_passed" => flat.fetch("sb", 12).to_i,
      "rebate_agreed" => flat.fetch("rebate", 8).to_i,
      "contract_signed" => flat.fetch("contract_signed", 20).to_i,
      "invoice_issued" => flat.fetch("invoice", 10).to_i
    }

    planning_weights = {
      "next_step" => flat.fetch("next_step", 15).to_i,
      "next_date" => flat.fetch("next_date", 8).to_i
    }

    {
      "status_weights" => status_weights,
      "approval_weights" => approval_weights,
      "planning_weights" => planning_weights,
      "scale" => {
        "avg_check" => flat.fetch("avg_check", 100_000).to_f,
        "scale_coef" => flat.fetch("scale_coef", 0.1).to_f
      },
      "abcd" => {
        "a" => flat.fetch("abcd_a", 1.5).to_f,
        "b" => flat.fetch("abcd_b", 1.2).to_f,
        "c" => flat.fetch("abcd_c", 1.0).to_f,
        "d" => flat.fetch("abcd_d", 0.5).to_f
      },
      "penalties" => {
        "per_day" => flat.fetch("penalty_per_day", 2).to_i,
        "stuck_status" => flat.fetch("penalty_stuck_status", 10).to_i
      },
      "money_bonus_percent" => flat.fetch("money_bonus_percent", 30).to_i,
      "competitor_multiplier" => 0.8
    }
  end
end
