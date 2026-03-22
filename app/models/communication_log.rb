# frozen_string_literal: true

class CommunicationLog < ApplicationRecord
  belongs_to :lead
  belongs_to :user

  validates :communication_type, presence: true
end
