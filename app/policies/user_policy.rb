# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index?
    user&.rop?
  end

  def show?
    user&.rop?
  end

  def create?
    user&.rop?
  end

  def update?
    user&.rop?
  end

  def destroy?
    user&.rop?
  end
end
