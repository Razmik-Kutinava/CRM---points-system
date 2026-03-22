# frozen_string_literal: true

module LeadPermittedParams
  extend ActiveSupport::Concern

  private

  def lead_column_permits
    (Lead.column_names - %w[id created_at updated_at]).map(&:to_sym)
  end

  def filter_lead_params_for_role(permitted)
    current_user.mop? ? permitted.except(:responsible_id) : permitted
  end
end
