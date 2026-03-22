# frozen_string_literal: true

namespace :backend do
  desc "Полный прогон бэкенда: test:prepare + RSpec + test/backend_integration_runner.rb"
  task :verify do
    env = { "RAILS_ENV" => "test" }
    puts "== db:test:prepare =="
    raise "db:test:prepare failed" unless system(env, "bundle", "exec", "rails", "db:test:prepare")

    puts "== rspec =="
    raise "rspec failed" unless system(env, "bundle", "exec", "rspec")

    puts "== backend_integration_runner =="
    raise "runner failed" unless system(env, "bundle", "exec", "rails", "runner", "test/backend_integration_runner.rb")

    puts "== backend:verify OK =="
  end
end
