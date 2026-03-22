# frozen_string_literal: true

class PostponeHistory < ApplicationRecord
  belongs_to :lead
  belongs_to :user

  validates :old_date, :new_date, presence: true
end
