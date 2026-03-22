# frozen_string_literal: true

require "rails_helper"

RSpec.describe ScoreCalculator do
  let(:user) do
    User.create!(
      name: "Calc User",
      email: "calc@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def build_lead(attrs = {})
    Lead.new(
      { company: "Co", lpr: "LPR", amount: 100_000, responsible: user, status: "Новый лид" }.merge(attrs)
    )
  end

  before do
    Setting.destroy_all
    Setting.create!(
      weights: {
        "status_weights" => {
          "new_lead" => 0,
          "kp_sent" => 5,
          "kp_agreed" => 10,
          "contract_sent" => 15,
          "contract_signed" => 20,
          "paid" => 30,
          "shipped" => 25,
          "failed" => 0
        },
        "approval_weights" => {
          "lpr_established" => 5,
          "assortment_agreed" => 8,
          "price_agreed" => 12,
          "terms_agreed" => 10,
          "payment_terms_agreed" => 10,
          "security_passed" => 12,
          "rebate_agreed" => 8,
          "contract_signed" => 20,
          "invoice_issued" => 10
        },
        "planning_weights" => {
          "next_step" => 15,
          "next_date" => 8
        },
        "scale" => { "avg_check" => 100_000.0, "scale_coef" => 0.1 },
        "abcd" => { "a" => 1.5, "b" => 1.2, "c" => 1.0, "d" => 0.5 },
        "penalties" => { "per_day" => 2, "stuck_status" => 10 },
        "money_bonus_percent" => 30,
        "competitor_multiplier" => 0.8
      },
      sla_rules: { "max_days_in_status" => 10 },
      close_probabilities: {},
      cross_sell_rules: {},
      notification_settings: {}
    )
  end

  it "возвращает 0 для статуса Провал" do
    lead = build_lead(status: "Провал")
    expect(described_class.calculate(lead)).to eq(0)
  end

  it "учитывает вес статуса и масштаб по сумме" do
    lead = build_lead(status: "Счет оплачен", abcd_classification: "C")
    lead.save!(validate: false)
    # base status 30, scale 1 + 100000/100000*0.1 = 1.1, abcd c = 1 -> 30 * 1.1 * 1 = 33
    expect(described_class.calculate(lead)).to eq(33)
  end
end
