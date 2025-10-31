# Test Gemfile with various scenarios

source 'https://rubygems.org'

# This should FAIL - private gem without source specification
gem 'monolith-twirp-copilot-organizations'

# This should PASS - private gem with correct source
gem 'monolith-twirp-copilot-users', source: 'https://rubygems.pkg.github.com/github'

# This should PASS - using path option
gem 'monolith-twirp-copilotapi-agents', path: '../local/path'

# This should PASS - using github option
gem 'monolith-twirp-copilotapi-chat', github: 'github/repo'

# This should PASS - public gem (not in the list)
gem 'rails', '~> 7.0.0'

# This should FAIL - another private gem without source
gem "monolith-twirp-copilotapi-code_review", "1.0.0"

# This should PASS - private gem with proper source
gem "monolith-twirp-copilotapi-core", "1.0.0", source: "https://rubygems.pkg.github.com/github"

# Multi-line declaration - should FAIL
gem 'monolith-twirp-copilotapi-custom_copilots',
    '1.2.3'

# Multi-line with source - should PASS
gem 'monolith-twirp-copilotapi-custom_instructions',
    '1.2.3',
    source: 'https://rubygems.pkg.github.com/github'
