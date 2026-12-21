# frozen_string_literal: true

module SolidInteractor
  # Class-level DSL (inputs, input, outputs) and the .call entrypoint.
  module ClassMethods
    def call(data = {})
      obj = new(data)
      obj.call
      obj.__send__ :validate_outputs!
      obj.__send__ :outputs
    rescue FrozenError => e
      # Only wrap errors raised by the inputs struct itself, not unrelated frozen objects
      if obj && e.receiver.equal?(obj.__send__(:inputs))
        raise InputsMutationError, "inputs are read-only: #{e.message}"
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
      set_input_inclusions!(name, **arguments)
    end

    def outputs(*attrs)
      @allowed_outputs ||= []
      @allowed_outputs.concat(attrs)
    end

    def output(name, **arguments)
      @output_options ||= []
      @output_options << { name => arguments.keys.map(&:to_sym) }

      outputs(name)
      set_output_types!(name, **arguments)
    end

    def inputs_struct
      @inputs_struct ||= begin
        keys = resolved_allowed_inputs
        keys.empty? ? Struct.new(nil, keyword_init: true) : Struct.new(*keys, keyword_init: true)
      end
    end

    def outputs_struct
      @outputs_struct ||= begin
        keys = resolved_allowed_outputs
        keys.empty? ? nil : Struct.new(*keys, keyword_init: true)
      end
    end

    def resolved_allowed_inputs
      ancestors.filter_map { |a| a.allowed_inputs if a.respond_to?(:allowed_inputs) }.flatten.uniq.map(&:to_sym)
    end

    def resolved_allowed_outputs
      ancestors.filter_map { |a| a.allowed_outputs if a.respond_to?(:allowed_outputs) }.flatten.uniq.map(&:to_sym)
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

    def input_inclusions
      @input_inclusions || {}
    end

    def input_options
      @input_options || []
    end

    def output_types
      @output_types || {}
    end

    def output_options
      @output_options || []
    end

    private

    def set_default_input_values!(name, **arguments)
      return unless arguments.key?(:default) || arguments.key?('default')

      @default_input_values ||= {}
      default = arguments.key?(:default) ? arguments[:default] : arguments['default']
      @default_input_values[name] = default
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

    def set_input_inclusions!(name, **arguments)
      @input_inclusions ||= {}
      inclusion = arguments.key?(:in) ? arguments[:in] : arguments['in']

      @input_inclusions[name] = inclusion if arguments.key?(:in) || arguments.key?('in')
    end

    def set_output_types!(name, **arguments)
      @output_types ||= {}
      type = arguments[:type] || arguments['type']

      @output_types[name] = type if type
    end
  end
end
