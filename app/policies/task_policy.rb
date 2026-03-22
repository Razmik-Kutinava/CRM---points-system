# frozen_string_literal: true

class TaskPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user

      if user.rop?
        scope.all
      else
        scope.where(assigned_to_id: user.id)
      end
    end
  end

  def index?
    user.present?
  end

  def show?
    user.rop? || record.assigned_to_id == user.id
  end

  def create?
    user.rop?
  end

  def update?
    user.rop?
  end

  def destroy?
    user.rop?
  end

  def complete?
    user.rop? || record.assigned_to_id == user.id
  end
end
