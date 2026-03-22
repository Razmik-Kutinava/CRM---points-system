# frozen_string_literal: true

# AASM: имена состояний — латиница; в БД в колонке `status` — русские строки.
# Базовый AASM делает read_attribute.to_sym и получает :"Новый лид" вместо :new_lead.
module LeadStateMachine
  extend ActiveSupport::Concern

  STATUS_DB_TO_AASM = {
    "Новый лид" => :new_lead,
    "КП отправлено" => :kp_sent,
    "Согласие на КП" => :kp_agreed,
    "Договор отправлен" => :contract_sent,
    "Договор подписан" => :contract_signed,
    "Счет оплачен" => :paid,
    "Отгружено" => :shipped,
    "Провал" => :failed
  }.freeze

  AASM_STATE_TO_DB = STATUS_DB_TO_AASM.invert.freeze

  module RussianStatusPersistence
    # @see AASM::Persistence::Base#aasm_read_state
    def aasm_read_state(name = :default)
      attribute_name = self.class.aasm(name).attribute_name
      raw = read_attribute(attribute_name)
      if !raw || raw.to_s.empty?
        aasm_new_record? ? aasm(name).determine_state_name(self.class.aasm(name).initial_state) : nil
      else
        LeadStateMachine::STATUS_DB_TO_AASM[raw.to_s] || raw.to_sym
      end
    end

    def aasm_write_state_attribute(state, name = :default)
      db_value = LeadStateMachine::AASM_STATE_TO_DB[state.to_sym] || state.to_s
      write_attribute(self.class.aasm(name).attribute_name, db_value)
    end
  end

  included do
    include AASM

    aasm column: :status, create_scopes: false do
      state :new_lead, initial: true
      state :kp_sent
      state :kp_agreed
      state :contract_sent
      state :contract_signed
      state :paid
      state :shipped
      state :failed
    end

    prepend RussianStatusPersistence
  end
end
