# frozen_string_literal: true

module SolidInteractor
  module Validators
    class InputTypes < Base
      def initialize(inputs, input_types)
        @inputs = inputs
        @input_types = input_types
      end

      def validate!
        @input_types.each do |name, types|
          unless valid_type_specification?(types)
            raise InvalidInputTypeOptionError.new(input_name: name)
          end

          value = @inputs[name]
          expected = Array(types)
          
          next if value.nil? || expected.any? { |type| value.is_a?(type) }

          raise InputTypeError.new(input_name: name, expected_types: expected, actual_value: value)
        end
      end

      private

      def valid_type_specification?(types)
        expected_types = types.is_a?(Array) ? types : [types]
        !expected_types.empty? && expected_types.all? { |type| type.is_a?(Class) }
      end
    end
  end
end
