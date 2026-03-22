# frozen_string_literal: true

class Task < ApplicationRecord
  belongs_to :lead, optional: true
  belongs_to :assigned_to, class_name: "User", inverse_of: :tasks_assigned
  belongs_to :created_by, class_name: "User", inverse_of: :tasks_created

  has_many :notifications, dependent: :destroy

  validates :title, presence: true
end
