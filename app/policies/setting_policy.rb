# frozen_string_literal: true

class SettingPolicy < ApplicationPolicy
  def index?
    show?
  end

  def show?
    user&.rop?
  end

  def update?
    user&.rop?
  end
end
