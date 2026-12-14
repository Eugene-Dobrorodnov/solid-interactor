# frozen_string_literal: true

module SolidInteractor
  module Validators
    class RequiredInputs < Base
      def initialize(inputs, required_inputs)
        super()
        @inputs = inputs
        @required_inputs = required_inputs
      end

      def call
        @required_inputs.each do |name|
          raise MissingInputError, "#{name} is required" if @inputs[name].nil?
        end
      end
    end
  end
end
