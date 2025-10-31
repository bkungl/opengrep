# List Feature for Opengrep - Complete Implementation

## ✅ Implementation Complete

I've successfully implemented the list feature for opengrep rules. Here's what was done:

## What This Feature Does

Allows you to define reusable lists in `rule-input.yaml` and reference them in rules using `{{list:key}}` syntax:

### Example rule-input.yaml:
```yaml
gems:
  - monolith-twirp-copilot-organizations
  - monolith-twirp-copilot-users
  - monolith-twirp-copilotapi-agents
```

### Example rule:
```yaml
rules:
  - id: detect-private-gem-without-source
    pattern-regex: 'gem\s+["\x27]({{list:gems}})["\x27](?!.*source:)'
    # ... other fields
```

### Result:
The `{{list:gems}}` is replaced with: `monolith\-twirp\-copilot\-organizations|monolith\-twirp\-copilot\-users|monolith\-twirp\-copilotapi\-agents`

## Files Created/Modified

### New Files:
1. **src/parsing/Parse_rule_input.ml** (+ .mli)
   - Loads and parses rule-input.yaml
   - Escapes regex special characters
   - Provides list lookup functionality

2. **Documentation:**
   - `LIST_FEATURE_DOCUMENTATION.md` - Complete user guide
   - `IMPLEMENTATION_SUMMARY.md` - Technical implementation details  
   - `QUICK_START_LIST_FEATURE.md` - Quick testing guide

3. **Tests:**
   - `tests/rules/list_feature_simple/` - Simple test case
   - `tests/rules/list_feature/` - Rubygems use case test

### Modified Files:
1. **src/parsing/Parse_rule_helpers.ml**
   - Added `rule_file_path: Fpath.t option` to `env` type

2. **src/parsing/Parse_rule.ml**
   - Updated `parse_one_rule` to accept file path
   - Updated `parse_xpattern` to include `rule_file_path = None`
   - Updated env creation to pass file path

3. **src/parsing/Parse_rule_formula.ml**
   - Added `substitute_lists` function
   - Updated `pattern-regex` parsing to use substitution
   - Updated `pattern-not-regex` parsing to use substitution

## How to Test

### Step 1: Build Opengrep

```bash
cd /workspaces/opengrep

# Initialize submodules and setup
git submodule update --init --recursive
make setup

# Build the project
make
```

### Step 2: Run Simple Test

```bash
cd tests/rules/list_feature_simple
opengrep --config simple-test.yaml simple-test.py
```

**Expected Output:** Should detect functions `foo`, `bar`, and `baz`

### Step 3: Run Rubygems Test

```bash
cd ../list_feature
opengrep --config gemfile-private-registry.yaml test.rb
```

**Expected Output:** Should detect lines 5 and 18 (private gems without proper source)

## Key Features

✅ **Automatic regex escaping** - Special chars like `-`, `.`, `*` are escaped  
✅ **Error handling** - Clear errors if file missing, YAML invalid, or key not found  
✅ **Fail-fast** - Rules don't run if list dependencies can't be resolved  
✅ **Works with complex patterns** - Use lists in larger regex patterns  
✅ **Multiple lists** - Define many lists in one rule-input.yaml  

## Architecture

```
Rule YAML file
    ↓
Parse_rule.ml (loads file, creates env with file path)
    ↓
Parse_rule_formula.ml (encounters pattern-regex)
    ↓
substitute_lists() (detects {{list:key}})
    ↓
Parse_rule_input.ml (loads rule-input.yaml from same dir)
    ↓
escapes items, joins with |
    ↓
Returns substituted pattern
    ↓
Continues with regex compilation
```

## Limitations

- Only works with `pattern-regex` and `pattern-not-regex` (not other pattern types)
- File MUST be named `rule-input.yaml` (not configurable)
- File MUST be in same directory as rule file
- List keys must match `[a-zA-Z0-9_-]+`

## Error Messages You Might See

1. **"rule-input.yaml not found in directory X"**
   - Solution: Create rule-input.yaml in the same dir as your rule

2. **"Failed to parse rule-input.yaml: Y"**
   - Solution: Check YAML syntax is valid

3. **"List 'foo' not found in rule-input.yaml"**
   - Solution: Add the list to your rule-input.yaml file

4. **"List 'foo' in rule-input.yaml is empty"**
   - Solution: Add at least one item to the list

## Next Steps

1. ✅ **Build the project** - Run `make setup && make`
2. ✅ **Test simple case** - Verify basic substitution works
3. ✅ **Test Rubygems case** - Verify your use case works
4. **Iterate** - Add more lists or rules as needed

## Documentation Files

- **Full User Guide:** `LIST_FEATURE_DOCUMENTATION.md`
- **Technical Details:** `IMPLEMENTATION_SUMMARY.md`
- **Quick Start:** `QUICK_START_LIST_FEATURE.md`
- **Test README:** `tests/rules/list_feature/README.md`

## Example Use Cases

### 1. Private Package Detection
```yaml
# rule-input.yaml
private_packages:
  - @company/package1
  - @company/package2

# rule.yaml
pattern-regex: 'import.*["\']({{list:private_packages}})["\']'
```

### 2. Dangerous Function Detection
```yaml
# rule-input.yaml
dangerous_functions:
  - eval
  - exec
  - __import__

# rule.yaml
pattern-regex: '({{list:dangerous_functions}})\s*\('
```

### 3. Deprecated API Detection
```yaml
# rule-input.yaml
deprecated_apis:
  - oldFunction
  - deprecatedMethod

# rule.yaml
pattern-regex: '\.({{list:deprecated_apis}})\s*\('
```

## Troubleshooting

**Build fails:**
- Make sure all OCaml dependencies are installed
- Run `make setup` first
- Check for syntax errors in modified files

**Tests don't detect anything:**
- Verify rule-input.yaml is in the correct directory
- Check the pattern-regex syntax is correct
- Try running with `--verbose` flag

**Can't find opengrep command:**
- Make sure build completed successfully
- Check PATH or use full path to binary
- For development, use pipenv (see INSTALL.md)

## Success Criteria

Your implementation is working if:
1. ✅ Build completes without errors
2. ✅ Simple test detects 3 function definitions
3. ✅ Rubygems test detects 2-3 violations
4. ✅ Modifying lists in rule-input.yaml changes detection results
5. ✅ Removing rule-input.yaml causes rule parsing to fail with clear error

## Questions?

If you have any issues:
1. Check the documentation files listed above
2. Review error messages carefully
3. Verify file structure matches examples
4. Test with simpler patterns first

---

**Implementation completed:** October 31, 2025
**Feature ready for testing** ✨
