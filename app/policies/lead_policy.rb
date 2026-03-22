# frozen_string_literal: true

class LeadPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user

      if user.rop?
        scope.all
      else
        scope.where(responsible_id: user.id)
      end
    end
  end

  def index?
    user.present?
  end

  def show?
    user.rop? || record.responsible_id == user.id
  end

  def create?
    user.present?
  end

  def update?
    user.rop? || record.responsible_id == user.id
  end

  def destroy?
    user.rop?
  end

  def change_responsible?
    user.rop?
  end

  def take?
    user.rop?
  end

  def export?
    user.present?
  end
end
