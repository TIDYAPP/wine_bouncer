# frozen_string_literal: true

require 'rails_helper'
require 'generators/wine_bouncer/initializer_generator'

describe 'Sorbet signatures' do
  it 'all name types that exist' do
    %w(default protected swagger).each { |strategy| require "wine_bouncer/auth_strategies/#{strategy}" }

    expect { T::Utils.run_all_sig_blocks }.not_to raise_error
  end
end
