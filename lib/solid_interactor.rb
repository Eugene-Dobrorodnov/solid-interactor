# frozen_string_literal: true

# Base
require 'solid_interactor/base'
require 'solid_interactor/class_methods'
require 'solid_interactor/version'

# Errors
require 'solid_interactor/errors'

# Validations
require 'solid_interactor/validators/base'
require 'solid_interactor/validators/input_options'
require 'solid_interactor/validators/input_types'
require 'solid_interactor/validators/input_inclusions'
require 'solid_interactor/validators/required_inputs'
require 'solid_interactor/validators/output_options'
require 'solid_interactor/validators/output_types'

# This module helps to build pretty services.
#
# Implementation lives in lib/solid_interactor/ (Base, ClassMethods, Validators, Errors).
#
# @example
#   class UserFilter
#     include SolidInteractor
#
#     inputs :query
#     input :page, required: true, type: Integer
#     input :per_page, default: 10
#     input :allow_action, default: false
#     input :role, in: ['admin', 'user']
#     # or with lambda
#     input :per_page, default: -> { rand(10..100) }
#
#     outputs :scope
#
#     def call
#       outputs.scope =
#         User.where(
#           'login ILIKE ?',
#           "%#{User.sanitize_sql_like(inputs.query)}%"
#         ).page(inputs.page).per(inputs.per_page)
#     end
#   end
#
#   UserFilter.call(page: 1).scope
module SolidInteractor
  AVAILABLE_INPUT_OPTIONS = %i[required default type in].freeze
  AVAILABLE_OUTPUT_OPTIONS = %i[type].freeze

  def self.included(base)
    base.include(Base)
    base.extend(ClassMethods)
  end
end
