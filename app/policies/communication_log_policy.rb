# frozen_string_literal: true

class CommunicationLogPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user

      scope.where(lead_id: LeadPolicy::Scope.new(user, Lead).resolve)
    end
  end

  def show?
    lead_for_record && lead_policy(lead_for_record).show?
  end

  def create?
    l = lead_for_record
    l && lead_policy(l).update?
  end

  def update?
    lead_for_record && lead_policy(lead_for_record).update?
  end

  def destroy?
    user&.rop?
  end

  private

  def lead_for_record
    record.lead || (record.lead_id && Lead.find_by(id: record.lead_id))
  end

  def lead_policy(lead)
    LeadPolicy.new(user, lead)
  end
end
