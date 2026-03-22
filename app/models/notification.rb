# frozen_string_literal: true

class Notification < ApplicationRecord
  belongs_to :user
  belongs_to :lead, optional: true
  belongs_to :task, optional: true

  validates :notification_type, :title, presence: true
end
