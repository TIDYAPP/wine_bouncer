# frozen_string_literal: true

require 'rails_helper'

describe WineBouncer do
  before { described_class.configure { |c| c.auth_strategy = :default } }

  it 'keeps config private' do
    expect { described_class.config }.to raise_error(NoMethodError, /private method/)
  end

  it 'gives the configuration that configure yields' do
    yielded = nil
    returned = described_class.configure { |c| yielded = c }

    expect(returned).to be(yielded)
    expect(described_class.configuration).to be(yielded)
  end
end
