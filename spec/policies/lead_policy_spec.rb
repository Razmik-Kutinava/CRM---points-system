# frozen_string_literal: true

require "rails_helper"

RSpec.describe LeadPolicy, type: :policy do
  let(:mop_a) { create_user(role: :mop, email: "mopa_#{SecureRandom.hex(4)}@t.test") }
  let(:mop_b) { create_user(role: :mop, email: "mopb_#{SecureRandom.hex(4)}@t.test") }
  let(:rop) { create_user(role: :rop, email: "rop_#{SecureRandom.hex(4)}@t.test") }
  let(:lead_a) { create_lead_for(mop_a) }

  describe LeadPolicy::Scope do
    it "returns only own leads for МОП" do
      create_lead_for(mop_b)
      resolved = described_class.new(mop_a, Lead.all).resolve
      expect(resolved).to contain_exactly(lead_a)
    end

    it "returns all leads for РОП" do
      other = create_lead_for(mop_b)
      resolved = described_class.new(rop, Lead.all).resolve
      expect(resolved).to include(lead_a, other)
    end
  end

  describe "#destroy?" do
    it "denies МОП" do
      expect(described_class.new(mop_a, lead_a).destroy?).to be false
    end

    it "allows РОП" do
      expect(described_class.new(rop, lead_a).destroy?).to be true
    end
  end

  describe "#change_responsible?" do
    it "denies МОП" do
      expect(described_class.new(mop_a, lead_a).change_responsible?).to be false
    end

    it "allows РОП" do
      expect(described_class.new(rop, lead_a).change_responsible?).to be true
    end
  end
end
