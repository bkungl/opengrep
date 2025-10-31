# List Feature Tests

This directory contains test cases for the opengrep list feature.

## Test Structure

### list_feature_simple/
Simple test case demonstrating basic list substitution:
- `rule-input.yaml`: Defines a simple list of function names
- `simple-test.yaml`: Rule that detects functions from the list
- `simple-test.py`: Target file with matching and non-matching functions

**Expected Result**: Should detect function definitions for `foo`, `bar`, and `baz`

### list_feature/
Real-world test case for detecting private Ruby gems without proper source configuration:
- `rule-input.yaml`: List of private gem names
- `gemfile-private-registry.yaml`: Rule to detect gems without proper source
- `test.rb`: Sample Gemfile with various gem configurations

**Expected Result**: Should detect private gems that don't specify the correct source registry

## Running Tests

From the opengrep repository root:

```bash
# Build opengrep first
make

# Test simple case
cd tests/rules/list_feature_simple
opengrep --config simple-test.yaml simple-test.py

# Test Gemfile case
cd tests/rules/list_feature
opengrep --config gemfile-private-registry.yaml test.rb
```

## What Gets Tested

1. **Basic substitution**: `{{list:key}}` is replaced with escaped items joined by `|`
2. **Regex escaping**: Special characters in list items are properly escaped
3. **Error handling**: Missing files, invalid YAML, or missing keys cause rule parsing to fail
4. **Complex patterns**: Lists work within larger regex patterns with lookaheads/lookbehinds
5. **Multiple items**: Lists with multiple entries are properly joined

## Adding New Tests

To add a new test:

1. Create a new directory under `tests/rules/`
2. Add `rule-input.yaml` with your test lists
3. Add a rule file (`.yaml`) that uses `{{list:key}}` syntax
4. Add target files to scan
5. Document expected results in a comment

## Known Issues

- The build system needs to be properly set up to compile and test the feature
- Integration with the existing test framework may be needed
