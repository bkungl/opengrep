(* Parse_rule_input.mli *)

(** Type representing the contents of a rule-input.yaml file *)
type rule_input

(** Load and parse a rule-input.yaml file from the given directory.
    Returns Error with a message if the file doesn't exist or can't be parsed. *)
val load_rule_input : Fpath.t -> (rule_input, string) result

(** Get a list by key from a rule_input. Returns None if the key doesn't exist. *)
val get_list : rule_input -> string -> string list option

(** Escape regex special characters in a string.
    For example, "my-gem" becomes "my\\-gem" *)
val escape_regex_chars : string -> string
