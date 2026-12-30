# frozen_string_literal: true

module SolidInteractor
  module Validators
    class RequiredInputs < Base
      def initialize(inputs, required_inputs)
        @inputs = inputs
        @required_inputs = required_inputs
      end

      def validate!
        @required_inputs.each do |name|
          raise MissingInputError.new(input_name: name) if @inputs[name].nil?
        end
      end
    end
  end
end
