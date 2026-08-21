# frozen_string_literal: true

require_relative "lib/tama/version"

Gem::Specification.new do |spec|
  spec.name = "tama-rb"
  spec.version = Tama::VERSION
  spec.authors = ["Zack Siri"]
  spec.summary = "Ruby client for Tama APIs"
  spec.description = "An HTTP client with immutable models for the Tama neural, memory, perception, agentic, and broadcast APIs."
  spec.homepage = "https://github.com/upmaru/tama-rb"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  spec.metadata = {
    "source_code_uri" => spec.homepage,
    "changelog_uri" => "#{spec.homepage}/blob/main/CHANGELOG.md",
    "rubygems_mfa_required" => "true"
  }

  spec.files = Dir.glob("lib/**/*", File::FNM_DOTMATCH).select { |file| File.file?(file) } +
    %w[README.md CHANGELOG.md LICENSE]
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", ">= 2.0", "< 3.0"
  spec.add_dependency "faraday-retry", ">= 2.0", "< 3.0"
  spec.add_dependency "json", ">= 2.6"
end
