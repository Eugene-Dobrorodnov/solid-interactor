# frozen_string_literal: true

module SolidInteractor
  module Validators
    class InputInclusions < Base
      def initialize(inputs, input_inclusions)
        super()
        @inputs = inputs
        @input_inclusions = input_inclusions
      end

      def call
        @input_inclusions.each do |name, inclusion|
          value = @inputs[name]
          next if value.nil? || inclusion.include?(value)

          raise InputInclusionError, "#{name} must be included in #{inclusion.inspect}"
        end
      end
    end
  end
end
