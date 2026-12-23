# typed: strong
# frozen_string_literal: true

# Tapioca loads these before it writes the gem RBIs, so what they define is included.
require 'active_support/all'
require 'action_controller/railtie'
require 'active_record/railtie'
require 'rails/generators'
require 'grape'
require 'doorkeeper'
