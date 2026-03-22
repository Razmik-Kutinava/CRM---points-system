# frozen_string_literal: true

require "rails_helper"

RSpec.describe Lead, type: :model do
  let(:user) do
    User.create!(
      name: "M",
      email: "m_#{SecureRandom.hex(4)}@t.com",
      password: "password123",
      password_confirmation: "password123",
      role: :mop
    )
  end

  def build_lead(attrs = {})
    described_class.new(
      company: "C",
      lpr: "L",
      amount: 100_000,
      status: "Новый лид",
      responsible: user,
      **attrs
    )
  end

  it "requires core attributes" do
    expect(build_lead(company: nil)).not_to be_valid
  end

  it "requires failure_reason for Провал" do
    lead = build_lead(status: "Провал")
    expect(lead).not_to be_valid
    lead.failure_reason = :price
    expect(lead).to be_valid
  end

  it "requires paid_amount and actual_payment_date for Счет оплачен" do
    lead = build_lead(status: "Счет оплачен")
    expect(lead).not_to be_valid
    lead.assign_attributes(paid_amount: 100_000, actual_payment_date: Date.current)
    expect(lead).to be_valid
  end

  it "recalculates score after save" do
    lead = build_lead
    lead.save!
    lead.reload
    expect(lead.score).to be >= 0
    expect(lead.priority).to be_present
  end
end
