# frozen_string_literal: true

class NotificationPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user

      scope.where(user_id: user.id)
    end
  end

  def index?
    user.present?
  end

  def show?
    record.user_id == user.id
  end

  def update?
    record.user_id == user.id
  end

  def mark_as_read?
    update?
  end
end
