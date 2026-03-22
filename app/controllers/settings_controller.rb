# frozen_string_literal: true

class SettingsController < ApplicationController
  before_action :authenticate_user!

  def show
    @setting = Setting.instance
    authorize @setting
  end

  def update
    @setting = Setting.instance
    authorize @setting
    attrs = build_setting_attributes
    if @setting.update(attrs)
      redirect_to setting_path, notice: "Настройки сохранены"
    else
      flash.now[:alert] = @setting.errors.full_messages.presence&.join(", ") || "Не удалось сохранить настройки."
      render :show, status: :unprocessable_entity
    end
  end

  private

  def build_setting_attributes
    s = params.require(:setting).permit(
      weights: SettingsHelper::WEIGHT_FIELDS.keys,
      sla_rules: SettingsHelper::SLA_FIELDS.keys,
      notification_settings: SettingsHelper::NOTIFICATION_FIELDS.keys,
      close_probabilities: SettingsHelper::CLOSE_PROBABILITY_LABELS.keys
    )
    {
      weights: normalize_weights(s[:weights]),
      sla_rules: normalize_sla(s[:sla_rules]),
      notification_settings: normalize_notifications(s[:notification_settings]),
      close_probabilities: normalize_close_probs(s[:close_probabilities]),
      cross_sell_rules: @setting.cross_sell_rules
    }
  end

  def normalize_weights(raw)
    return {} if raw.blank?

    raw.to_unsafe_h.transform_values { |v| coerce_number(v) }
  end

  def normalize_sla(raw)
    return {} if raw.blank?

    raw.to_unsafe_h.transform_values { |v| coerce_number(v).to_i }
  end

  def normalize_close_probs(raw)
    return {} if raw.blank?

    raw.to_unsafe_h.transform_values { |v| coerce_number(v).to_i.clamp(0, 100) }
  end

  def normalize_notifications(raw)
    SettingsHelper::NOTIFICATION_FIELDS.keys.index_with do |key|
      v = raw&.dig(key) || raw&.dig(key.to_s)
      v == "1" || v == true || v == "on"
    end
  end

  def coerce_number(value)
    return value if value.is_a?(Numeric)

    str = value.to_s.strip.delete(" ")
    return 0 if str.blank?

    str.match?(/\A-?\d+\z/) ? str.to_i : str.to_f
  end
end
