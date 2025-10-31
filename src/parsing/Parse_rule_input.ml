(* Parse_rule_input.ml
 *
 * Module for parsing rule-input.yaml files that contain lists
 * of values to be substituted into rule patterns.
 *
 * A rule-input.yaml file should have the following structure:
 * ```yaml
 * list_name:
 *   - item1
 *   - item2
 *   - item3
 * another_list:
 *   - itemA
 *   - itemB
 * ```
 *)

open Common
open Fpath_.Operators
module G = AST_generic

(* Result bind operator *)
let ( let/ ) = Result.bind

(** Type representing the contents of a rule-input.yaml file *)
type rule_input = {
  lists : (string * string list) list; (* key -> list of values *)
}

(** Parse a YAML expression into a string list *)
let parse_string_list (expr : G.expr) : (string list, string) result =
  match expr.e with
  | G.Container (Array, (_, items, _)) ->
      items
      |> List_.map (fun item ->
             match item.G.e with
             | G.L (String (_, (s, _), _)) -> Ok s
             | _ -> Error "List items must be strings")
      |> Base.Result.all
  | _ -> Error "Expected a list (array) of strings"

(** Parse the rule-input.yaml AST into a rule_input structure *)
let parse_rule_input_ast (program : G.program) : (rule_input, string) result =
  match program with
  | [ { s = G.ExprStmt ({ e = G.Container (Dict, (_, entries, _)); _ }, _); _ } ]
    ->
      let/ lists =
        entries
        |> List_.map (fun entry ->
               match entry.G.e with
               | G.Container
                   ( Tuple,
                     ( _,
                       [
                         { e = G.L (String (_, (key, _), _)); _ }; value_expr;
                       ],
                       _ ) ) ->
                   let/ values = parse_string_list value_expr in
                   Ok (key, values)
               | _ -> Error "Invalid structure in rule-input.yaml")
        |> Base.Result.all
      in
      Ok { lists }
  | [] -> Ok { lists = [] }
  | _ -> Error "rule-input.yaml must contain a YAML dictionary at the root"

(** Load and parse a rule-input.yaml file from the given directory *)
let load_rule_input (rule_dir : Fpath.t) : (rule_input, string) result =
  let input_file = rule_dir / "rule-input.yaml" in
  if not (Sys.file_exists !!input_file) then
    Error
      (Printf.sprintf "rule-input.yaml not found in directory %s" !!rule_dir)
  else
    try
      let str = UFile.read_file input_file in
      let program = Yaml_to_generic.parse_yaml_file ~is_target:false input_file str in
      parse_rule_input_ast program
    with
    | Parsing_error.Other_error (msg, _) ->
        Error (Printf.sprintf "Failed to parse rule-input.yaml: %s" msg)
    | e ->
        Error
          (Printf.sprintf "Error loading rule-input.yaml: %s"
             (Printexc.to_string e))

(** Get a list by key from a rule_input *)
let get_list (input : rule_input) (key : string) : string list option =
  List.assoc_opt key input.lists

(** Escape regex special characters in a string *)
let escape_regex_chars (s : string) : string =
  let special_chars = [ '\\'; '.'; '*'; '+'; '?'; '|'; '('; ')'; '['; ']'; '{'; '}'; '^'; '$'; '-' ] in
  let buf = Buffer.create (String.length s * 2) in
  String.iter (fun c ->
    if List.mem c special_chars then (
      Buffer.add_char buf '\\';
      Buffer.add_char buf c
    ) else
      Buffer.add_char buf c
  ) s;
  Buffer.contents buf
