# frozen_string_literal: true

require_relative 'support/test_application'

RSpec.configure do |config|
  config.before(:suite) { TestApplication.instance.prepare }
  config.before { TestApplication.instance.clear }
end
