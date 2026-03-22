ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)
# PaperTrail 16 официально тестируется с AR < 8.1; Rails 8.1.x — предупреждение см. paper_trail/compatibility.rb
ENV["PT_SILENCE_AR_COMPAT_WARNING"] ||= "true"

# WSL: из окружения часто приходят GEM_HOME/GEM_PATH от Windows (RubyInstaller) — Bundler
# ищет гемы не в каталоге rbenv Linux и выдаёт «Could not find … in locally installed gems».
if ENV["WSL_DISTRO_NAME"]
  ENV.delete("GEM_HOME")
  ENV.delete("GEM_PATH")
  ENV.delete("GEM_ROOT")
end

require "bundler/setup" # Set up gems listed in the Gemfile.
require "bootsnap/setup" # Speed up boot time by caching expensive operations.
