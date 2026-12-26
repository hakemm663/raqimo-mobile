source "https://rubygems.org"

gem "fastlane", ">= 2.243"
# Before 3.4 a crafted zip could write outside its folder (GHSA-47m2-wp7j-p9vc).
gem "rubyzip", "~> 3.7.0"

plugins_path = File.join(File.dirname(__FILE__), 'fastlane', 'Pluginfile')
eval_gemfile(plugins_path) if File.exist?(plugins_path)
