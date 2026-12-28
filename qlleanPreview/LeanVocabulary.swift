/// Words with a color of their own, following the official grammar
/// (leanprover/vscode-lean4, syntaxes/lean4.json). Tactics are not colored there either.
enum LeanVocabulary {

    /// Keywords followed by the name being defined.
    static let definitionKeywords = words("""
        def theorem lemma abbrev structure class inductive coinductive instance axiom
        """)

    static let keywords = definitionKeywords.union(words("""
        Prop Type Sort true false
        local scoped partial unsafe nonrec public private protected noncomputable meta
        attribute show have haveI using from suffices nomatch nofun no_index elab elab_rules
        set_option initialize builtin_initialize example termination_by termination_by?
        decreasing_by partial_fixpoint inductive_fixpoint coinductive_fixpoint
        universe variable module import open export prelude renaming hiding
        do by by? let letI let_expr extends mutual mut where rec
        declare_syntax_cat syntax macro macro_rules max_prec leading_parser trailing_parser
        deriving fun section namespace end prefix postfix infix infixl infixr notation
        if bif then else calc match matches match_expr with forall for while repeat unless until
        try catch finally return continue break exists mod_cast include include_str in omit opaque
        simproc dsimproc simproc_decl dsimproc_decl binder_predicate seal unseal nat_lit
        run_cmd run_elab run_meta add_decl_doc register_option register_simp_attr
        s! m! panic! unreachable! assert! println! dbg_trace throwError throwErrorAt
        #print #eval #eval! #reduce #synth #widget #where #version #with_exporting
        #check #check_failure #check_tactic #check_simp #guard #guard_expr #guard_msgs
        """))

    static let unfinishedMarkers = words("sorry admit #exit")

    private static func words(_ list: String) -> Set<String> {
        Set(list.split(whereSeparator: \.isWhitespace).map(String.init))
    }
}
