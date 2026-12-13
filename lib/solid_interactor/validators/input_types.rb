# frozen_string_literal: true

module SolidInteractor
  module Validators
    class InputTypes < Base
      def initialize(inputs, input_types)
        super()
        @inputs = inputs
        @input_types = input_types
      end

      def call
        @input_types.each do |name, types|
          value = @inputs[name]
          expected = Array(types)
          next if value.nil? || expected.any? { |type| value.is_a?(type) }

          raise Errors::InputTypeError, "#{name} must be #{expected.join(' or ')}, got #{value.class}"
        end
      end
    end
  end
end
