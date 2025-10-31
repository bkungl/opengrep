# List Feature Implementation Summary

## What Was Implemented

I've added a new capability to opengrep rules that allows you to provide lists of values in a separate YAML file and reference them in your rule patterns. This is particularly useful for maintaining lists of private dependencies, package names, or other values that need to be checked across multiple rules.

## How It Works

### User Perspective

1. **Create a `rule-input.yaml` file** in the same directory as your rule:
   ```yaml
   gems:
     - monolith-twirp-copilot-organizations
     - monolith-twirp-copilot-users
     - monolith-twirp-copilotapi-agents
   ```

2. **Reference the list in your rule** using `{{list:key}}` syntax:
   ```yaml
   rules:
     - id: detect-private-gem-without-source
       pattern-regex: 'gem\s+["\x27]({{list:gems}})["\x27](?!.*source:)'
   ```

3. **The list is automatically substituted** with properly escaped values joined by `|`:
   ```regex
   gem\s+["\x27](monolith\-twirp\-copilot\-organizations|monolith\-twirp\-copilot\-users|monolith\-twirp\-copilotapi\-agents)["\x27](?!.*source:)
   ```

### Technical Implementation

#### Files Created

1. **`src/parsing/Parse_rule_input.ml`** and `.mli`:
   - Handles loading and parsing `rule-input.yaml` files
   - Provides functions to extract lists by key
   - Implements regex character escaping for list items

2. **Modified Files**:
   - `src/parsing/Parse_rule_helpers.ml`: Added `rule_file_path` field to the `env` type
   - `src/parsing/Parse_rule.ml`: Updated to pass file path through to `parse_one_rule`
   - `src/parsing/Parse_rule_formula.ml`: Added `substitute_lists` function and integrated it into `pattern-regex` and `pattern-not-regex` parsing

#### Key Features

- **Automatic escaping**: Regex special characters in list items are automatically escaped
- **Error handling**: Clear error messages if:
  - `rule-input.yaml` is missing
  - The YAML is malformed
  - A referenced list key doesn't exist
  - A list is empty
- **Fail-fast**: Rules fail to parse if their list dependencies can't be resolved
- **Language-agnostic**: Works with any language that opengrep supports

## Testing

### Test Files Created

1. **Simple Test** (`tests/rules/list_feature_simple/`):
   - Demonstrates basic list substitution
   - Tests function name detection in Python

2. **Real-World Test** (`tests/rules/list_feature/`):
   - Implements your Rubygems use case
   - Detects private gems without proper source configuration
   - Includes comprehensive test cases

### Documentation

- **`LIST_FEATURE_DOCUMENTATION.md`**: Complete user guide with examples and usage instructions
- **`tests/rules/list_feature/README.md`**: Test documentation and expected results

## How to Test Locally

### Prerequisites

You'll need to build opengrep from source. Since the development environment wasn't fully set up in this container, you'll need to:

1. **Set up the build environment**:
   ```bash
   git submodule update --init --recursive
   make setup
   ```

2. **Build the project**:
   ```bash
   make
   ```

### Running Tests

Once built, test the feature:

```bash
# Simple test
cd tests/rules/list_feature_simple
opengrep --config simple-test.yaml simple-test.py

# Gemfile test
cd tests/rules/list_feature
opengrep --config gemfile-private-registry.yaml test.rb
```

### Expected Results

**Simple test**: Should detect function definitions for `foo`, `bar`, and `baz`

**Gemfile test**: Should detect lines like:
- `gem 'monolith-twirp-copilot-organizations'` (missing source) ❌
- `gem "monolith-twirp-copilotapi-code_review", "1.0.0"` (missing source) ❌

But NOT detect:
- `gem 'monolith-twirp-copilot-users', source: 'https://rubygems.pkg.github.com/github'` ✅
- `gem 'rails', '~> 7.0.0'` (public gem, not in list) ✅

## Code Changes Summary

### New Module: Parse_rule_input

```ocaml
(* Loads and parses rule-input.yaml *)
val load_rule_input : Fpath.t -> (rule_input, string) result

(* Gets a list by key *)
val get_list : rule_input -> string -> string list option

(* Escapes regex special characters *)
val escape_regex_chars : string -> string
```

### Modified: Parse_rule_helpers

```ocaml
type env = {
  (* ... existing fields ... *)
  rule_file_path : Fpath.t option;  (* NEW *)
}
```

### Modified: Parse_rule_formula

```ocaml
(* New function to substitute {{list:key}} patterns *)
let substitute_lists (env : env) (pattern : string) : 
    (string, Rule_error.t) result

(* Updated pattern-regex parsing to use substitution *)
| "pattern-regex" ->
    let/ original_str, tok = parse_string_wrap env key value in
    let/ substituted_str = substitute_lists env original_str in
    (* ... continue with regex parsing ... *)
```

### Modified: Parse_rule

```ocaml
(* Updated signature to accept file path *)
let parse_one_rule ~rewrite_rule_ids (rule_file : Fpath.t option) 
    (i : int) (rule : G.expr) : (Rule.t, Rule_error.t) result

(* Updated to pass file path to env *)
let env = {
  (* ... *)
  rule_file_path = rule_file;
}
```

## Design Decisions

1. **Fixed filename**: `rule-input.yaml` must be used (not configurable)
   - Simplifies discovery and conventions
   - Can be extended later if needed

2. **Same directory requirement**: Input file must be in same dir as rule
   - Makes it easy to keep rules and data together
   - Supports modular rule organization

3. **Fail-fast on errors**: Any list resolution error fails rule parsing
   - Prevents silent failures
   - Ensures rules never run with unresolved dependencies

4. **Automatic escaping**: Regex special chars are escaped automatically
   - Users don't need to worry about regex syntax
   - Prevents common errors with chars like `-`, `.`, etc.

5. **Works only with pattern-regex**: Limited to regex patterns initially
   - Simplest implementation
   - Can be extended to other pattern types later

## Potential Issues & Solutions

### Build System

**Issue**: The OCaml build environment wasn't fully set up in the dev container.

**Solution**: Users will need to run `make setup` to initialize the build environment before testing.

### Integration Testing

**Issue**: The changes haven't been tested with a full build yet.

**Solution**: After building, run the provided test cases to verify functionality.

### Performance

**Issue**: Loading `rule-input.yaml` happens during rule parsing.

**Solution**: This is acceptable since rule parsing happens once at startup. The file is small and parsing is fast.

## Future Enhancements

Possible improvements:
1. Support for lists in other pattern types (not just regex)
2. Multiple list files or custom filenames via rule configuration
3. List composition or inheritance
4. Caching of loaded rule-input files
5. External data source integration (e.g., from APIs)

## Next Steps

1. **Build the project**: Run `make setup && make` to compile
2. **Run tests**: Execute the test commands from the test directories
3. **Validate**: Ensure all tests pass and rules work as expected
4. **Iterate**: Based on test results, make any necessary adjustments

## Questions or Issues?

If you encounter any problems:
1. Check that all files were created correctly
2. Verify the build completes without errors
3. Review error messages carefully - they should point to the specific issue
4. Check the `LIST_FEATURE_DOCUMENTATION.md` for usage details
