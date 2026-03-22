# frozen_string_literal: true

# Синглтон настроек (веса — вложенный JSON после миграций).
Setting.instance

# --- Учётные записи для локальной работы (пароль: password123) ---
rop = User.find_or_initialize_by(email: "rop@example.local")
if rop.new_record?
  rop.assign_attributes(
    name: "РОП (seed)",
    password: "password123",
    password_confirmation: "password123",
    role: :rop
  )
  rop.save!
end

3.times do |i|
  u = User.find_or_initialize_by(email: "mop#{i + 1}@example.local")
  next unless u.new_record?

  u.assign_attributes(
    name: "МОП #{i + 1} (seed)",
    password: "password123",
    password_confirmation: "password123",
    role: :mop
  )
  u.save!
end

# --- Очистка старых демо-данных из прошлых версий сидов (не трогает ваши лиды) ---
Lead.where("company LIKE ?", "Демо «Софт»%").destroy_all
Task.where("title ILIKE ?", "%(демо)%").destroy_all
Notification.where("title ILIKE ?", "%демо%").destroy_all
