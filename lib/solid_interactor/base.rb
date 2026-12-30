# frozen_string_literal: true

module SolidInteractor
  # Instance-level behavior mixed into every class that includes SolidInteractor.
  module Base
    def initialize(data = {})
      @inputs  = build_inputs(data)
      @outputs = build_outputs

      apply_default_input_values!
      validate_inputs!
      validate_output_options!

      @inputs.freeze
    end

    def call
      raise NoMethodError, __method__
    end

    private

    def build_inputs(data)
      normalized_data = data.is_a?(Hash) ? data.transform_keys(&:to_sym) : data

      if normalized_data.is_a?(Hash)
        unknown_keys = normalized_data.keys - self.class.resolved_allowed_inputs
        raise UnknownInputError.new(unknown_inputs: unknown_keys) unless unknown_keys.empty?
      end

      self.class.inputs_struct.new(normalized_data)
    end

    def build_outputs
      self.class.outputs_struct&.new
    end

    def apply_default_input_values!
      default_input_values.each do |name, value|
        next unless @inputs[name].nil?

        @inputs[name] = value.is_a?(Proc) ? value.call : value
      end
    end

    def validate_inputs!
      Validators::InputOptions.new(input_options).validate!
      Validators::RequiredInputs.new(@inputs, required_inputs).validate!
      Validators::InputTypes.new(@inputs, input_types).validate!
      Validators::InputInclusions.new(@inputs, input_inclusions).validate!
    end

    def validate_outputs!
      Validators::OutputTypes.new(@outputs, output_types).validate!
    end

    def validate_output_options!
      Validators::OutputOptions.new(output_options).validate!
    end

    def inputs
      @inputs
    end

    def outputs
      @outputs
    end

    def allowed_inputs
      if inherited?
        ancestors_values(:allowed_inputs).flatten.uniq
      else
        self.class.allowed_inputs&.uniq&.map(&:to_sym)
      end
    end

    def allowed_outputs
      if inherited?
        ancestors_values(:allowed_outputs).flatten.uniq
      else
        self.class.allowed_outputs&.uniq&.map(&:to_sym)
      end
    end

    def default_input_values
      if inherited?
        ancestors_values(:default_input_values, reverse: true).inject({}, :merge)
      else
        self.class.default_input_values
      end
    end

    def required_inputs
      if inherited?
        ancestors_values(:required_inputs).flatten.uniq
      else
        self.class.required_inputs
      end
    end

    def input_types
      if inherited?
        ancestors_values(:input_types, reverse: true).inject({}, :merge)
      else
        self.class.input_types
      end
    end

    def input_inclusions
      if inherited?
        ancestors_values(:input_inclusions, reverse: true).inject({}, :merge)
      else
        self.class.input_inclusions
      end
    end

    def input_options
      if inherited?
        ancestors_values(:input_options).flatten.uniq
      else
        self.class.input_options.uniq
      end
    end

    def output_types
      if inherited?
        ancestors_values(:output_types, reverse: true).inject({}, :merge)
      else
        self.class.output_types
      end
    end

    def output_options
      if inherited?
        ancestors_values(:output_options).flatten.uniq
      else
        self.class.output_options.uniq
      end
    end

    # Collects non-empty values of a class-level setting from every ancestor that defines it.
    def ancestors_values(method_name, reverse: false)
      ancestors = self.class.ancestors
      ancestors = ancestors.reverse if reverse

      ancestors.filter_map do |ancestor|
        ancestor.public_send(method_name) if ancestor.respond_to?(method_name)
      end.reject(&:empty?)
    end

    def inherited?
      superclass = self.class.superclass

      superclass != Object && superclass.include?(SolidInteractor)
    end
  end
end
