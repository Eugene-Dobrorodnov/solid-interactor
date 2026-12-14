# frozen_string_literal: true

module SolidInteractor
  module Validators
    class InputOptions < Base
      def initialize(input_options)
        super()
        @input_options = input_options
      end

      def call
        invalid_options = @input_options.flat_map(&:values).flatten - AVAILABLE_INPUT_OPTIONS
        return if invalid_options.empty?

        raise InvalidInputOptionError, "Input contains not allowed options: #{invalid_options.join(', ')}"
      end
    end
  end
end
