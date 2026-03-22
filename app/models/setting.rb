# frozen_string_literal: true

class Setting < ApplicationRecord
  self.table_name = "settings"

  def self.instance
    first_or_create!
  end
end
