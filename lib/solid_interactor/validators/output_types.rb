# frozen_string_literal: true

module SolidInteractor
  module Validators
    class OutputTypes < Base
      def initialize(outputs, output_types)
        super()
        @outputs = outputs
        @output_types = output_types
      end

      def call
        @output_types.each do |name, types|
          value = @outputs[name]
          expected = Array(types)
          next if value.nil? || expected.any? { |type| value.is_a?(type) }

          raise OutputTypeError, "#{name} must be #{expected.join(' or ')}, got #{value.class}"
        end
      end
    end
  end
end
