# frozen_string_literal: true

module SolidInteractor
  # Class-level DSL (inputs, input, outputs) and the .call entrypoint.
  module ClassMethods
    def call(data = {})
      obj = new(data)
      obj.call
      obj.__send__ :outputs
    rescue FrozenError => e
      # Only wrap errors raised by the inputs struct itself, not unrelated frozen objects
      if obj && e.receiver.equal?(obj.__send__(:inputs))
        raise Errors::InputsMutationError, "inputs are read-only: #{e.message}"
      end

      raise e
    end

    def inputs(*attrs)
      @allowed_inputs ||= []

      attrs.each do |attr|
        @allowed_inputs << attr
      end
    end

    def input(name, **arguments)
      @input_options ||= []
      @input_options << { name => arguments.keys.map(&:to_sym) }

      @allowed_inputs ||= []
      @allowed_inputs << name

      set_default_input_values!(name, **arguments)
      set_required_inputs!(name, **arguments)
      set_input_types!(name, **arguments)
    end

    def outputs(*attrs)
      @allowed_outputs = attrs
    end

    def allowed_inputs
      @allowed_inputs || []
    end

    def default_input_values
      @default_input_values || {}
    end

    def allowed_outputs
      @allowed_outputs || []
    end

    def required_inputs
      @required_inputs || []
    end

    def input_types
      @input_types || {}
    end

    def input_options
      @input_options || []
    end

    private

    def set_default_input_values!(name, **arguments)
      @default_input_values ||= {}

      default = arguments.values_at(:default, 'default').compact.first
      return unless arguments.key?(:default) || arguments.key?('default')

      @default_input_values[name] = default.is_a?(Proc) ? default.call : default
    end

    def set_required_inputs!(name, **arguments)
      @required_inputs ||= []
      @required_inputs << name if arguments[:required] || arguments['required']
    end

    def set_input_types!(name, **arguments)
      @input_types ||= {}
      type = arguments[:type] || arguments['type']

      @input_types[name] = type if type
    end
  end
end
