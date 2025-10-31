# Quick Start: Testing the List Feature

## Build Opengrep

```bash
cd /workspaces/opengrep
git submodule update --init --recursive
make setup
make
```

## Test 1: Simple Function Detection

```bash
cd tests/rules/list_feature_simple
opengrep --config simple-test.yaml simple-test.py
```

**Expected**: Detects `foo()`, `bar()`, and `baz()` functions

## Test 2: Rubygems Private Registry Check

```bash
cd ../list_feature
opengrep --config gemfile-private-registry.yaml test.rb
```

**Expected**: Detects private gems without proper source specifications

## File Structure

Each test directory contains:
- `rule-input.yaml` - List definitions
- `*.yaml` - Rule file(s) using `{{list:key}}` syntax
- Test target files (`.py`, `.rb`, etc.)

## Syntax

In your `rule-input.yaml`:
```yaml
my_list:
  - item1
  - item2
```

In your rule:
```yaml
pattern-regex: 'some_pattern_({{list:my_list}})_end'
```

Result:
```regex
some_pattern_(item1|item2)_end
```

## Documentation

- Full guide: `LIST_FEATURE_DOCUMENTATION.md`
- Implementation details: `IMPLEMENTATION_SUMMARY.md`
- Test README: `tests/rules/list_feature/README.md`
