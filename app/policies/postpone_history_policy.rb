# frozen_string_literal: true

class PostponeHistoryPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user

      scope.where(lead_id: LeadPolicy::Scope.new(user, Lead).resolve)
    end
  end

  def show?
    LeadPolicy.new(user, record.lead).show?
  end

  def create?
    LeadPolicy.new(user, record.lead).update?
  end

  def update?
    user&.rop?
  end

  def destroy?
    user&.rop?
  end
end
