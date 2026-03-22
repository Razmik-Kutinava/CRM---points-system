# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable

  enum :role, { mop: 0, rop: 1 }, default: :mop

  has_many :assigned_leads, class_name: "Lead", foreign_key: :responsible_id, inverse_of: :responsible,
                            dependent: :restrict_with_error
  has_many :lead_histories, dependent: :restrict_with_error
  has_many :tasks_assigned, class_name: "Task", foreign_key: :assigned_to_id, inverse_of: :assigned_to,
                            dependent: :restrict_with_error
  has_many :tasks_created, class_name: "Task", foreign_key: :created_by_id, inverse_of: :created_by,
                           dependent: :restrict_with_error
  has_many :postpone_histories, dependent: :restrict_with_error
  has_many :communication_logs, dependent: :restrict_with_error
  has_many :notifications, dependent: :destroy

  validates :name, presence: true
end
