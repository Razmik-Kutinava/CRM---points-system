# frozen_string_literal: true

module RequestHelpers
  def create_user(role: :mop, name: "Spec User", email: nil)
    suffix = SecureRandom.hex(4)
    User.create!(
      name: name,
      email: email || "#{role}_#{suffix}@rspec.test",
      password: "password123",
      password_confirmation: "password123",
      role: role
    )
  end

  def create_lead_for(user, attrs = {})
    Lead.create!(
      {
        company: "Spec Co",
        lpr: "ЛПР",
        amount: 100_000,
        status: "Новый лид",
        responsible: user
      }.merge(attrs)
    )
  end

  def ensure_setting
    Setting.instance
  end
end

RSpec.configure do |config|
  config.include RequestHelpers, type: :request
  config.include RequestHelpers, type: :policy
end
