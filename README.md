# SolidInteractor

Lightweight, zero-dependency implementation of the Interactor pattern for Ruby. Organizes complex business logic into single-purpose, composable service objects with built-in context management.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'solid_interactor'
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install solid_interactor

## Usage

Include `SolidInteractor` in your service class, declare its contract, and implement `#call`:
```ruby
class SearchArticles
  include SolidInteractor

  inputs :keyword
  input :limit, required: true, type: Integer
  input :published, default: true

  outputs :scope, :total

  def call
    outputs.scope = Article.where(published: inputs.published)
    outputs.scope = outputs.scope.where("title ILIKE ?", "%#{inputs.keyword}%") if inputs.keyword
    outputs.scope = outputs.scope.limit(inputs.limit)
    outputs.total = outputs.scope.count
  end
end
```

Invoke the service with `.call` and access declared outputs directly on the result:

```ruby
result = SearchArticles.call(keyword: "ruby", limit: 5)
result.scope # => ActiveRecord::Relation
result.total   # => 42
```

#### Input Options

* `required: true` — raises a validation error when the argument is omitted.
* `type: ClassName` — validates that the supplied value is an instance of the specified class.
* `in: values` — validates that the supplied value is included in the given collection. Missing and `nil` values are allowed.
* `default: value_or_proc` — sets a fallback value or evaluates a lambda when no value is passed.

Options can be combined for an input:

```ruby
input :role, in: ['admin', 'user'], required: true, type: String
```

Declare typed outputs with `output`; their values are validated after `#call`:

```ruby
output :total, type: Integer
```

Output declarations and their types are inherited, and a subclass can override a parent's output type.

### Immutable Inputs

The `inputs` object is frozen before `#call` runs. Attempting to reassign or mutate an input attribute inside the interactor raises `SolidInteractor::InputsMutationError`:

```ruby
def call
  inputs.limit = 20 # => raises SolidInteractor::InputsMutationError: inputs are read-only
end
```

### Errors

All exceptions inherit from `SolidInteractor::Error`:

* `SolidInteractor::MissingInputError` — required input is missing or `nil`.
* `SolidInteractor::UnknownInputError` — undeclared input key passed to `.call`.
* `SolidInteractor::InputTypeError` — input value does not match the expected `type:`.
* `SolidInteractor::OutputTypeError` — output value does not match the expected `type:`.
* `SolidInteractor::InputInclusionError` — input value is not included in the expected `in:`.
* `SolidInteractor::InputsMutationError` — attempt to modify `inputs` inside `#call`.
* `SolidInteractor::InvalidInputOptionError` — unknown option passed to `input` DSL.
* `SolidInteractor::InvalidOutputOptionError` — unknown option passed to `output` DSL.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
