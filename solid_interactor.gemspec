# frozen_string_literal: true

require_relative "lib/solid_interactor/version"

Gem::Specification.new do |spec|
  spec.name          = "solid_interactor"
  spec.version       = SolidInteractor::VERSION
  spec.authors       = ["Eugene Dobrorodnov"]
  spec.email         = ["ei.dobrorodnov@gmail.com"]

  spec.summary       = "Solid Interactor"
  spec.description   = "A small service-object mixin. A class that does include SolidInteractor declares typed inputs and outputs."
  spec.homepage      = "https://github.com/Eugene-Dobrorodnov/solid-interactor"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/Eugene-Dobrorodnov/solid-interactor"
  spec.metadata["changelog_uri"] = "https://github.com/Eugene-Dobrorodnov/solid-interactor"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{\A(?:test|spec|features)/}) }
  end
  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Uncomment to register a new dependency of your gem
  # spec.add_dependency "example-gem", "~> 1.0"
  spec.add_development_dependency "rspec", "~> 3.0"

  # For more information and examples about making a new gem, checkout our
  # guide at: https://bundler.io/guides/creating_gem.html
end
