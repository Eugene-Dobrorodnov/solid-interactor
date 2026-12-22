# frozen_string_literal: true

module SolidInteractor
  module Validators
    class OutputTypes < Base
      def initialize(outputs, output_types)
        @outputs = outputs
        @output_types = output_types
      end

      def validate!
        @output_types.each do |name, types|
          unless valid_type_specification?(types)
            raise InvalidOutputTypeOptionError.new(output_name: name)
          end

          value = @outputs[name]
          expected = Array(types)
          next if value.nil? || expected.any? { |type| value.is_a?(type) }

          raise OutputTypeError.new(
            output_name: name,
            expected_types: expected,
            actual_value: value
          )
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
