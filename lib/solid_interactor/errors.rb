# frozen_string_literal: true

module SolidInteractor
  class Error < StandardError; end

  class InputsMutationError < Error; end

  class InputTypeError < Error
    def initialize(input_name: nil, expected_types: nil, actual_value: nil)
      @input_name = input_name
      @expected_types = expected_types
      @actual_value = actual_value
      super()
    end

    def message
      "#{@input_name} must be #{Array(@expected_types).join(' or ')}, got #{@actual_value.class}"
    end
  end

  class OutputTypeError < Error
    def initialize(output_name: nil, expected_types: nil, actual_value: nil)
      @output_name = output_name
      @expected_types = expected_types
      @actual_value = actual_value
      super()
    end

    def message
      "#{@output_name} must be #{Array(@expected_types).join(' or ')}, got #{@actual_value.class}"
    end
  end

  class InputInclusionError < Error
    def initialize(message = nil, input_name: nil, allowed_values: nil)
      @input_name = input_name
      @allowed_values = allowed_values
      super()
    end

    def message
      "#{@input_name} must be included in #{@allowed_values.inspect}"
    end
  end

  class MissingInputError < Error
    def initialize(input_name: nil)
      @input_name = input_name
      super()
    end

    def message
      "#{@input_name} is required"
    end
  end

  class UnknownInputError < Error
    def initialize(unknown_inputs: nil)
      @unknown_inputs = unknown_inputs
      super()
    end

    def message
      "Unknown inputs: #{Array(@unknown_inputs).join(', ')}"
    end
  end

  # InvalidInputOptionError

  class InvalidInputOptionError < Error
    def initialize(invalid_options: nil)
      @invalid_options = invalid_options
      super()
    end

    def message
      "Input contains not allowed options: #{Array(@invalid_options).join(', ')}"
    end
  end

  class InvalidInputTypeOptionError < InvalidInputOptionError
    def initialize(input_name: nil)
      @input_name = input_name
      super()
    end

    def message
      "input #{@input_name} type must be a Class or an Array of Classes"
    end
  end

  class InvalidInputInclusionOptionError < InvalidInputOptionError
    def initialize(input_name: nil)
      @input_name = input_name
      super()
    end

    def message
      "input #{@input_name} in must respond to include?"
    end
  end

  # InvalidOutputOptionError

  class InvalidOutputOptionError < Error
    def initialize(invalid_options: nil)
      @invalid_options = invalid_options
      super()
    end

    def message
      "Output contains not allowed options: #{Array(@invalid_options).join(', ')}"
    end
  end

  class InvalidOutputTypeOptionError < InvalidOutputOptionError
    def initialize(output_name: nil)
      @output_name = output_name
      super()
    end

    def message
      "output #{@output_name} type must be a Class or an Array of Classes"
    end
  end
end
