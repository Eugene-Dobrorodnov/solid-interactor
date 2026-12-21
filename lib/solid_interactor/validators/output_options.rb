# frozen_string_literal: true

module SolidInteractor
  module Validators
    class OutputOptions < Base
      def initialize(output_options)
        super()
        @output_options = output_options
      end

      def call
        invalid_options = @output_options.flat_map(&:values).flatten - AVAILABLE_OUTPUT_OPTIONS
        return if invalid_options.empty?

        raise InvalidOutputOptionError, "Output contains not allowed options: #{invalid_options.join(', ')}"
      end
    end
  end
end
