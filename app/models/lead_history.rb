# frozen_string_literal: true

class LeadHistory < ApplicationRecord
  belongs_to :lead
  belongs_to :user

  validates :event_type, presence: true
end
