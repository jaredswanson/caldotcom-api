# frozen_string_literal: true

require_relative "lib/caldotcom/version"

Gem::Specification.new do |spec|
  spec.name = "caldotcom-api"
  spec.version = Caldotcom::VERSION
  spec.authors = ["Jared Swanson"]
  spec.email = ["jaredmswanson@gmail.com"]

  spec.summary = "Ruby client for the Cal.com API v2"
  spec.description = "A complete Ruby wrapper for the Cal.com API v2 covering bookings, event types, " \
                      "schedules, teams, organizations, and every other resource in the v2 surface, " \
                      "with lazy pagination, typed outputs, and a Sandi-Metz-style resource layout."
  spec.homepage = "https://github.com/jaredswanson/caldotcom-api"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir.glob("{lib,exe}/**/*", File::FNM_DOTMATCH, base: __dir__).reject { |f| File.directory?(f) } +
               Dir.glob("{README*,LICENSE*,CHANGELOG*,*.gemspec}", base: __dir__)
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", "~> 2.0"

  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "webmock", "~> 3.0"
end
