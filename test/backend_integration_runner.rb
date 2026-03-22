# frozen_string_literal: true

# Сквозной сценарий из test/BACKEND_TESTING_GUIDE.md
# Запуск: bin/rails runner test/backend_integration_runner.rb
# Рекомендуется: RAILS_ENV=test (после db:test:prepare) или development с db:seed
#
# Имя файла без суффикса _test.rb — иначе `rails test` подхватит файл как Minitest и выполнит при загрузке.

require_relative "../config/environment"

puts "\n" + ("=" * 60)
puts "CRM Backend Integration Test"
puts "=" * 60

if User.count.zero?
  puts "\n0. Нет пользователей — создаём минимального МОП для прогона..."
  User.create!(
    name: "Integration MOP",
    email: "mop-integration@example.test",
    password: "password123",
    password_confirmation: "password123",
    role: :mop
  )
end

puts "\n1. Данные..."
mop = User.find_by(role: :mop) || User.first
raise "Нет пользователя" unless mop

puts "\n2. Создание лида..."
lead = Lead.create!(
  company: "Интеграционный тест",
  lpr: "Тестов Тестович",
  amount: 1_000_000,
  status: "Новый лид",
  next_step: "Позвонить",
  next_date: Date.tomorrow,
  responsible: mop
)
puts "✅ Лид: #{lead.id}"

puts "\n3. Смена статусов (прямое обновление)..."
["КП отправлено", "Согласие на КП", "Договор отправлен"].each do |st|
  lead.update!(status: st)
end
lead.update!(status: "Договор подписан", expected_payment_date: 1.week.from_now.to_date)
puts "✅ Статус: #{lead.status}"

puts "\n4. Оплата..."
lead.update!(paid_amount: lead.amount, actual_payment_date: Date.current, status: "Счет оплачен")
lead.update!(status: "Отгружено")
puts "✅ Статус: #{lead.status}"

puts "\n5. Баллы..."
score = ScoreCalculator.calculate(lead.reload)
puts "✅ Score: #{score}"

puts "\n" + ("=" * 60)
puts "✅ Сценарий завершён"
puts "=" * 60
