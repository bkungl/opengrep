# List Feature for Opengrep Rules

## Overview

This feature allows you to define reusable lists of values in a `rule-input.yaml` file and reference them in your rule patterns using the `{{list:key}}` syntax. This is particularly useful for maintaining lists of private packages, dependency names, or other values that need to be checked across multiple rules or that change frequently.

## How It Works

### 1. Create a `rule-input.yaml` File

In the same directory as your rule file, create a file named `rule-input.yaml` with the following structure:

```yaml
list_name:
  - item1
  - item2
  - item3

another_list:
  - itemA
  - itemB
  - itemC
```

**Important**: The file MUST be named exactly `rule-input.yaml` and MUST be in the same directory as your rule file.

### 2. Reference Lists in Your Rules

In your rule's `pattern-regex` field, use the `{{list:key}}` syntax to reference a list:

```yaml
rules:
  - id: my-rule
    message: Found a match
    severity: WARNING
    languages:
      - python
    pattern-regex: 'import\s+({{list:list_name}})'
```

### 3. How Substitution Works

The `{{list:key}}` placeholder is replaced with a regex alternation of all items in the list:

- Items are automatically escaped for regex special characters
- For example, if your list contains `foo`, `bar-baz`, and `qux.test`:
  - The escaped values become: `foo`, `bar\-baz`, and `qux\.test`
  - These are joined with `|` to create: `foo|bar\-baz|qux\.test`

## Example: Detecting Private Gem Misconfigurations

### rule-input.yaml
```yaml
gems:
  - monolith-twirp-copilot-organizations
  - monolith-twirp-copilot-users
  - monolith-twirp-copilotapi-agents
```

### gemfile-check.yaml
```yaml
rules:
  - id: detect-private-gem-without-source
    message: |
      Private gem '$1' is not properly sourced from the private registry.
      All private gems must specify 'source: https://rubygems.pkg.github.com/github'
    severity: ERROR
    languages:
      - ruby
    pattern-regex: '^(?!\s{2,})gem\s+["\x27]({{list:gems}})["\x27](?!.*source:\s*["\x27]https://rubygems\.pkg\.github\.com/github)'
```

This will detect lines like:
- `gem 'monolith-twirp-copilot-organizations'` ❌ (missing source)
- `gem 'monolith-twirp-copilot-users', source: 'https://rubygems.pkg.github.com/github'` ✅ (has source)

## Error Handling

The feature includes robust error handling:

1. **Missing file**: If `rule-input.yaml` doesn't exist, the rule parsing will fail with a clear error message
2. **Malformed YAML**: If the file is not valid YAML, parsing fails
3. **Missing list key**: If you reference `{{list:foo}}` but `foo` doesn't exist in the file, parsing fails
4. **Empty list**: If a list exists but is empty, parsing fails

**All errors cause the rule to fail parsing**, ensuring you never run a rule with unresolved list dependencies.

## Testing Your Rules Locally

### Prerequisites

You need to build opengrep from source. Follow the instructions in `INSTALL.md`:

```bash
# From the opengrep repository root
git submodule update --init --recursive
make setup
make
```

### Running Tests

1. **Simple test**:
   ```bash
   cd tests/rules/list_feature_simple
   opengrep --config simple-test.yaml simple-test.py
   ```

   Expected: Should detect `foo`, `bar`, and `baz` function definitions

2. **Gemfile test**:
   ```bash
   cd tests/rules/list_feature
   opengrep --config gemfile-private-registry.yaml test.rb
   ```

   Expected: Should detect private gems without proper source specifications

### Debugging

If you encounter issues:

1. Check that `rule-input.yaml` exists in the same directory as your rule file
2. Verify the YAML syntax is correct
3. Ensure the list key you're referencing matches exactly (case-sensitive)
4. Check the opengrep error messages for specific issues

## Limitations

- Lists can only be used in `pattern-regex` and `pattern-not-regex` fields
- The `rule-input.yaml` file must be in the exact same directory as the rule file
- List names must match `[a-zA-Z0-9_-]+` (alphanumeric, underscores, and hyphens only)
- All list items must be strings in the YAML file

## Advanced Usage

### Multiple Lists

You can define multiple lists in one `rule-input.yaml`:

```yaml
private_packages:
  - pkg1
  - pkg2

dangerous_functions:
  - eval
  - exec
```

And use them in separate rules in the same directory:

```yaml
rules:
  - id: check-private-packages
    pattern-regex: 'import\s+({{list:private_packages}})'
    # ...
  
  - id: check-dangerous-functions
    pattern-regex: '({{list:dangerous_functions}})\('
    # ...
```

### Complex Regex Patterns

You can use lists as part of more complex regex patterns:

```yaml
# Match function calls with specific names
pattern-regex: 'def\s+({{list:function_names}})\s*\([^)]*\):'

# Match imports with version constraints  
pattern-regex: 'gem\s+["\x27]({{list:gems}})["\x27],\s*["\x27][^"]+["\x27]'

# Negative lookaheads for security checks
pattern-regex: '^({{list:private_deps}})(?!.*\bsource:)'
```

## Implementation Details

The feature is implemented in the opengrep core (OCaml):

- `Parse_rule_input.ml`: Handles loading and parsing `rule-input.yaml`
- `Parse_rule_formula.ml`: Performs the `{{list:key}}` substitution
- Pattern substitution happens during rule parsing, before regex compilation
- Regex special characters are automatically escaped using `\` prefix

## Future Enhancements

Possible future improvements:
- Support for lists in other pattern types (not just regex)
- Multiple list files or custom filenames
- List inheritance or composition
- Integration with external data sources
