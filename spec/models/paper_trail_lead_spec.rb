# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Lead PaperTrail", type: :model do
  let(:user) do
    User.create!(
      name: "U",
      email: "u_#{SecureRandom.hex(4)}@t.com",
      password: "password123",
      password_confirmation: "password123",
      role: :mop
    )
  end

  it "creates a version when tracked attributes change" do
    lead = Lead.create!(
      company: "PT",
      lpr: "L",
      amount: 50_000,
      status: "Новый лид",
      responsible: user
    )
    expect do
      PaperTrail.request(whodunnit: user.id.to_s) { lead.update!(status: "КП отправлено") }
    end.to change(PaperTrail::Version, :count).by_at_least(1)
  end
end
