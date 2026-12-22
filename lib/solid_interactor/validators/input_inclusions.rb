# frozen_string_literal: true

module SolidInteractor
  module Validators
    class InputInclusions < Base
      def initialize(inputs, input_inclusions)
        @inputs = inputs
        @input_inclusions = input_inclusions
      end

      def validate!
        @input_inclusions.each do |name, inclusion|
          unless inclusion.respond_to?(:include?)
            raise InvalidInputInclusionOptionError.new(input_name: name)
          end

          value = @inputs[name]
          
          next if value.nil? || inclusion.include?(value)

          raise InputInclusionError.new(input_name: name, allowed_values: inclusion)
        end
      end
    end
  end
end
