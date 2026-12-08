let () =
  (* Forces ocamlopt to embed the compiler's lib/ocaml path so Linux catches duneDeps leaks. *)
  print_endline Config.standard_library;

  (* Pulls in a C stub archive so macOS catches unstripped debug-map leaks. *)
  Printf.printf "%d\n" (Str.search_forward (Str.regexp "a") "a" 0)
