# frozen_string_literal: true

# The files in app/api do not define the constants that Zeitwerk expects from their names.
if Rails.autoloaders.main
  Rails.autoloaders.main.ignore(Rails.root.join('app', 'api'))
  Dir[Rails.root.join('app', 'api', '*.rb')].sort.each { |file| require file }
end
