#!/usr/bin/env ruby
# frozen_string_literal: true
# The incomplete-record-updates deletion in the compiler, haddock and
# Hadrian: Opt_WarnIncompletePatternsRecUpd out of Flags.hs and
# Session.hs; the three-way ExhaustivityCheckType collapsed (a
# non-exhaustive match is an error in every checked context, so
# `exhaustive` is a predicate on the context like `overlapping`, and
# DsNonExhaustivePatterns loses the field); the 23 sites the compiler's
# own pragmas hid, each an update after a match on the constructor that
# has the field, or a constructor application; haddock's
# unsetPatternMatchWarnings (a list of this one flag) and Hadrian's
# explicit flag for the ghc package. Exact replacements; aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
def rep(path, old, new, what = nil)
  s = File.read(path)
  n = s.scan(old).size
  abort "#{path}#{what && " (#{what})"}: #{n} matches for #{old[0, 60].inspect}" unless n == 1
  File.write(path, s.sub(old) { new })
end

# ---- the flag ------------------------------------------------------------------
rep 'compiler/GHC/Driver/Flags.hs', "   | Opt_WarnIncompletePatternsRecUpd\n", ''
rep 'compiler/GHC/Driver/Flags.hs', "  Opt_WarnIncompletePatternsRecUpd                -> \"incomplete-record-updates\" :| []\n", ''
rep 'compiler/GHC/Driver/Flags.hs', "        Opt_WarnIncompletePatternsRecUpd,\n", ''
rep 'compiler/GHC/Driver/Session.hs', "  Opt_WarnIncompletePatternsRecUpd -> warnSpec x\n", ''

# ---- the check type --------------------------------------------------------------
p = 'compiler/GHC/HsToCore/Pmc/Utils.hs'
rep p, "        exhaustivityCheckType,\n", ''
rep p, "import GHC.HsToCore.Errors.Types (ExhaustivityCheckType(..))\n", ''
rep p, <<-'OLD', ''
-- | Check whether the exhaustiveness checker should run (exhaustiveness
-- only). It always does where a non-exhaustive match is an error.
exhaustive :: DynFlags -> HsMatchContext fn -> Bool
exhaustive dflags ctxt = case exhaustivityCheckType ctxt of
  ExhaustivityError     -> True
  ExhaustivityWarning f -> wopt f dflags
  NoExhaustivityCheck   -> False

OLD
rep p, <<-'OLD', <<-'NEW'
-- | Denotes whether an exhaustiveness check is supported for a context
-- and, if so, whether a non-exhaustive match there is an error with no
-- flag (the former -Wincomplete-patterns and -Wincomplete-uni-patterns
-- warnings) or a warning under a flag (a record update).
exhaustivityCheckType :: HsMatchContext fn -> ExhaustivityCheckType
exhaustivityCheckType FunRhs{}           = ExhaustivityError
exhaustivityCheckType CaseAlt            = ExhaustivityError
exhaustivityCheckType IfAlt              = ExhaustivityError
exhaustivityCheckType (LamAlt _)         = ExhaustivityError
exhaustivityCheckType PatBindRhs         = ExhaustivityError
exhaustivityCheckType PatBindGuards      = ExhaustivityError
exhaustivityCheckType RecUpd             = ExhaustivityWarning Opt_WarnIncompletePatternsRecUpd
exhaustivityCheckType LazyPatCtx         = ExhaustivityError
exhaustivityCheckType ThPatSplice        = NoExhaustivityCheck
exhaustivityCheckType PatSynCtx          = NoExhaustivityCheck
exhaustivityCheckType ThPatQuote         = NoExhaustivityCheck
-- Don't check incomplete patterns in list comprehensions, pattern guards
-- etc. They are often *supposed* to be incomplete
exhaustivityCheckType StmtCtxt{}         = NoExhaustivityCheck
OLD
-- | Check whether the exhaustiveness checker should run for a context
-- (exhaustiveness only). It always does where GHC checked at all: a
-- non-exhaustive match is an error with no flag in every such context
-- (the former -Wincomplete-patterns, -Wincomplete-uni-patterns and
-- -Wincomplete-record-updates warnings).
exhaustive :: HsMatchContext fn -> Bool
exhaustive FunRhs{}           = True
exhaustive CaseAlt            = True
exhaustive IfAlt              = True
exhaustive (LamAlt _)         = True
exhaustive PatBindRhs         = True
exhaustive PatBindGuards      = True
exhaustive RecUpd             = True
exhaustive LazyPatCtx         = True
exhaustive ThPatSplice        = False
exhaustive PatSynCtx          = False
exhaustive ThPatQuote         = False
-- Don't check incomplete patterns in list comprehensions, pattern guards
-- etc. They are often *supposed* to be incomplete
exhaustive StmtCtxt{}         = False
NEW
p = 'compiler/GHC/HsToCore/Errors/Types.hs'
rep p, "                            !ExhaustivityCheckType\n", ''
rep p, <<-'OLD', ''
-- | What a non-exhaustive match is in a context: an error with no flag
-- (a function's equations, a case, a multi-way if, a lambda, a
-- lambda-case, a pattern binding or a lazy pattern: the contexts of
-- the former -Wincomplete-patterns and -Wincomplete-uni-patterns
-- warnings), a warning under a flag (-Wincomplete-record-updates), or
-- not checked at all.
data ExhaustivityCheckType
  = ExhaustivityError
  | ExhaustivityWarning !WarningFlag
  | NoExhaustivityCheck

OLD
p = 'compiler/GHC/HsToCore/Errors/Ppr.hs'
rep p, "    DsNonExhaustivePatterns kind _flag maxPatterns vars nablas\n", "    DsNonExhaustivePatterns kind maxPatterns vars nablas\n"
rep p, <<-'OLD', "    DsNonExhaustivePatterns{}   -> ErrorWithoutFlag\n"
    DsNonExhaustivePatterns _ check_type _ _ _ -> case check_type of
      ExhaustivityError     -> ErrorWithoutFlag
      ExhaustivityWarning f -> WarningWithFlag f
      NoExhaustivityCheck   -> WarningWithoutFlag
OLD
p = 'compiler/GHC/HsToCore/Pmc.hs'
rep p, "(DsNonExhaustivePatterns kind check_type maxPatterns vars unc_examples)", "(DsNonExhaustivePatterns kind maxPatterns vars unc_examples)"
rep p, "    flag_u = exhaustive dflags kind\n", "    flag_u = exhaustive kind\n"
rep p, "    check_type = exhaustivityCheckType kind\n", ''

# ---- the sites ---------------------------------------------------------------------
p = 'compiler/GHC/Types/Var.hs'
rep p, <<-'OLD', <<-'NEW'
setTcTyVarDetails :: TyVar -> TcTyVarDetails -> TyVar
setTcTyVarDetails tv details = tv { tc_tv_details = details }
OLD
-- The setters below match the constructor that has the field: a record
-- update that may fail is an error in this compiler, and the match makes
-- each update total (another constructor is a panic, which the update's
-- failure was at runtime).
setTcTyVarDetails :: TyVar -> TcTyVarDetails -> TyVar
setTcTyVarDetails tv@(TcTyVar {}) details = tv { tc_tv_details = details }
setTcTyVarDetails tv _ = pprPanic "setTcTyVarDetails" (ppr tv)
NEW
rep p, <<-'OLD', <<-'NEW'
lazySetIdInfo :: Id -> IdInfo -> Var
lazySetIdInfo id info = id { id_info = info }

setIdDetails :: Id -> IdDetails -> Id
setIdDetails id details = id { id_details = details }

globaliseId :: Id -> Id
-- ^ If it's a local, make it global
globaliseId id = id { idScope = GlobalId }
OLD
-- Each setter matches Id: see the comment on setTcTyVarDetails.
lazySetIdInfo :: Id -> IdInfo -> Var
lazySetIdInfo id@(Id {}) info = id { id_info = info }
lazySetIdInfo id _ = pprPanic "lazySetIdInfo" (ppr id)

setIdDetails :: Id -> IdDetails -> Id
setIdDetails id@(Id {}) details = id { id_details = details }
setIdDetails id _ = pprPanic "setIdDetails" (ppr id)

globaliseId :: Id -> Id
-- ^ If it's a local, make it global
globaliseId id@(Id {}) = id { idScope = GlobalId }
globaliseId id = pprPanic "globaliseId" (ppr id)
NEW
rep p, <<-'OLD', <<-'NEW'
setIdNotExported id = assert (isLocalId id) $
                      id { idScope = LocalId NotExported }
OLD
setIdNotExported id@(Id {}) = assert (isLocalId id) $
                              id { idScope = LocalId NotExported }
setIdNotExported id = pprPanic "setIdNotExported" (ppr id)
NEW
rep p, <<-'OLD', <<-'NEW'
setIdMult id !r | isId id = id { varMult = r }
                | otherwise = pprPanic "setIdMult" (ppr id <+> ppr r)
OLD
setIdMult id@(Id {}) !r = id { varMult = r }
setIdMult id r          = pprPanic "setIdMult" (ppr id <+> ppr r)
NEW

p = 'compiler/GHC/Core/Opt/Stats.hs'
rep p, <<-'OLD', <<-'NEW'
  | nl >= history_size = sc1 { n_log = 1, log1 = [tick], log2 = l1 }
  | otherwise          = sc1 { n_log = nl+1, log1 = tick : l1 }
  where
    sc1 = sc { ticks = tks+1, details = dts `addTick` tick }
OLD
  -- Updates of sc, matched above, not of an intermediate count: a record
  -- update that may fail is an error in this compiler
  | nl >= history_size = sc { ticks = tks', details = dts', n_log = 1, log1 = [tick], log2 = l1 }
  | otherwise          = sc { ticks = tks', details = dts', n_log = nl+1, log1 = tick : l1 }
  where
    tks' = tks+1
    dts' = dts `addTick` tick
NEW
rep p, <<-'OLD', <<-'NEW'
  = log_base { ticks = tks1 + tks2
             , details = MapStrict.unionWith (+) dts1 dts2 }
  where
        -- A hackish way of getting recent log info
    log_base | null (log1 sc2) = sc1    -- Nothing at all in sc2
             | null (log2 sc2) = sc2 { log2 = log1 sc1 }
             | otherwise       = sc2
OLD
  = SimplCount { ticks = tks1 + tks2
               , details = MapStrict.unionWith (+) dts1 dts2
               , n_log = nl, log1 = l1, log2 = l2 }
  where
        -- A hackish way of getting recent log info (the fields of the
        -- count chosen, read from sc1 and sc2, which are matched: a
        -- record update of a chosen count would be an update that may
        -- fail, an error in this compiler)
    (nl, l1, l2)
      | null (log1 sc2) = (n_log sc1, log1 sc1, log2 sc1)    -- Nothing at all in sc2
      | null (log2 sc2) = (n_log sc2, log1 sc2, log1 sc1)
      | otherwise       = (n_log sc2, log1 sc2, log2 sc2)
NEW

p = 'compiler/GHC/Hs/Utils.hs'
rep p, "  emptyTransStmt, mkGroupUsingStmt, mkGroupByUsingStmt,\n", "  mkGroupUsingStmt, mkGroupByUsingStmt,\n"
rep p, <<-'OLD', <<-'NEW'
emptyTransStmt :: AnnTransStmt -> StmtLR GhcPs GhcPs (LHsExpr GhcPs)
emptyTransStmt anns = TransStmt { trS_ext = anns
                                , trS_form = panic "emptyTransStmt: form"
                                , trS_stmts = [], trS_bndrs = []
                                , trS_by = Nothing, trS_using = noLocA noExpr
                                , trS_ret = noSyntaxExpr, trS_bind = noSyntaxExpr
                                , trS_fmap = noExpr }
mkTransformStmt    a ss u   = (emptyTransStmt a) { trS_form = ThenForm,  trS_stmts = ss, trS_using = u }
mkTransformByStmt  a ss u b = (emptyTransStmt a) { trS_form = ThenForm,  trS_stmts = ss, trS_using = u, trS_by = Just b }
mkGroupUsingStmt   a ss u   = (emptyTransStmt a) { trS_form = GroupForm, trS_stmts = ss, trS_using = u }
mkGroupByUsingStmt a ss b u = (emptyTransStmt a) { trS_form = GroupForm, trS_stmts = ss, trS_using = u, trS_by = Just b }
OLD
-- The four statements below share this constructor application (an
-- update of an empty statement's fields would be a record update that
-- may fail, an error in this compiler).
mkTransStmt :: AnnTransStmt -> TransForm -> [ExprLStmt GhcPs] -> LHsExpr GhcPs
            -> Maybe (LHsExpr GhcPs) -> StmtLR GhcPs GhcPs (LHsExpr GhcPs)
mkTransStmt anns form ss u by = TransStmt { trS_ext = anns
                                          , trS_form = form
                                          , trS_stmts = ss, trS_bndrs = []
                                          , trS_by = by, trS_using = u
                                          , trS_ret = noSyntaxExpr, trS_bind = noSyntaxExpr
                                          , trS_fmap = noExpr }
mkTransformStmt    a ss u   = mkTransStmt a ThenForm  ss u Nothing
mkTransformByStmt  a ss u b = mkTransStmt a ThenForm  ss u (Just b)
mkGroupUsingStmt   a ss u   = mkTransStmt a GroupForm ss u Nothing
mkGroupByUsingStmt a ss b u = mkTransStmt a GroupForm ss u (Just b)
NEW

p = 'compiler/GHC/Core/Opt/OccurAnal.hs'
rep p, "    occ'      = strongLoopBreaker { occ_tail = tail_info }\n",
       "    occ'      = IAmALoopBreaker { occ_rules_only = False, occ_tail = tail_info }\n                -- strongLoopBreaker with the tail-call info (an update of\n                -- the constant would be a record update that may fail,\n                -- an error in this compiler)\n"
rep p, "    occ'      = weakLoopBreaker { occ_tail = tail_info }\n",
       "    occ'      = IAmALoopBreaker { occ_rules_only = True, occ_tail = tail_info }\n                -- weakLoopBreaker with the tail-call info\n"

p = 'compiler/GHC/IfaceToCore.hs'
rep p, "    | IfaceClass{ ifBody = IfConcreteClass { ifSigs = ops1, ifMinDef = bf1 } } <- d1\n",
       "    | IfaceClass{ ifBody = body1@IfConcreteClass { ifSigs = ops1, ifMinDef = bf1 } } <- d1\n"
rep p, "      in d1 { ifBody = (ifBody d1) {\n", "      in d1 { ifBody = body1 {   -- the matched body, so the update is total\n"
rep p, <<-'OLD', <<-'NEW'
ifMaybeRoles _ = Nothing

OLD
ifMaybeRoles _ = Nothing

-- | The roles of a declaration that has them (the ones 'ifMaybeRoles'
-- reads); any other declaration is returned unchanged. A record update
-- of an arbitrary declaration would be one that may fail, an error in
-- this compiler.
setIfRoles :: [Role] -> IfaceDecl -> IfaceDecl
setIfRoles rs d@IfaceData{}    = d { ifRoles = rs }
setIfRoles rs d@IfaceSynonym{} = d { ifRoles = rs }
setIfRoles rs d@IfaceClass{}   = d { ifRoles = rs }
setIfRoles _  d                = d

NEW
rep p, "    = d1 { ifRoles = mergeRoles roles1 roles2 }\n", "    = setIfRoles (mergeRoles roles1 roles2) d1\n"

p = 'compiler/GHC/Core/Unfold/Make.hs'
rep p, "                        -> do_cunf size args src' tmpl'\n", "                        -> do_cunf fn_unf size args src' tmpl'\n"
rep p, <<-'OLD', <<-'NEW'
    do_cunf size args src' tmpl'
      | arityInfo fn_info > 0  -- See Note [certainlyWillInline: be careful of thunks]
OLD
    -- The unfolding is passed and matched, so its update below is total
    -- (a record update that may fail is an error in this compiler)
    do_cunf unf@(CoreUnfolding {}) size args src' tmpl'
      | arityInfo fn_info > 0  -- See Note [certainlyWillInline: be careful of thunks]
NEW
rep p, "      = Just (fn_unf { uf_src      = src'\n", "      = Just (unf { uf_src      = src'\n"
rep p, <<-'OLD', <<-'NEW'
      | otherwise
      = Nothing

{- Note [certainlyWillInline: be careful of thunks]
OLD
      | otherwise
      = Nothing
    do_cunf unf _ _ _ _ = pprPanic "certainlyWillInline" (ppr unf)

{- Note [certainlyWillInline: be careful of thunks]
NEW

p = 'compiler/GHC/HsToCore/Ticks.hs'
rep p, "    return $ L pos $ pat' { pat_ext = ext' }\n",
       "    -- pat, matched above, not pat': a record update that may fail is an\n    -- error in this compiler\n    return $ L pos $ pat { pat_rhs = rhs', pat_ext = ext' }\n"

p = 'compiler/GHC/Tc/Module.hs'
rep p, <<-'OLD', <<-'NEW'
              the_bind  = L loc $ (mkTopFunBind FromSource
                                     (L loc' fresh_it) matches)
                                         { fun_ext = fvs }
OLD
              the_bind  = L loc $ FunBind { fun_id      = L loc' fresh_it
                                          , fun_matches = mkMatchGroup FromSource noAnn (noLocA matches)
                                          , fun_ext     = fvs }
                          -- mkTopFunBind with the fvs (an update of its
                          -- result would be a record update that may
                          -- fail, an error in this compiler)
NEW

p = 'compiler/GHC/Tc/TyCl/Class.hs'
rep p, <<-'OLD', <<-'NEW'
             lm_bind     = dm_bind { fun_id = L (l2l bind_loc) local_dm_name }
                             -- Substitute the local_meth_name for the binder
                             -- NB: the binding is always a FunBind
OLD
             lm_bind     = case dm_bind of
               FunBind {} -> dm_bind { fun_id = L (l2l bind_loc) local_dm_name }
               _          -> pprPanic "tcDefMeth" (ppr dm_bind)
                             -- Substitute the local_meth_name for the binder
                             -- NB: the binding is always a FunBind, matched
                             -- so the update is total (an error otherwise)
NEW

p = 'compiler/GHC/Tc/TyCl/Instance.hs'
rep p, <<-'OLD', <<-'NEW'
       ; let lm_bind = meth_bind { fun_id = L (noAnnSrcSpan bndr_loc)
                                              (idName local_meth_id) }
                       -- Substitute the local_meth_name for the binder
                       -- NB: the binding is always a FunBind
OLD
       ; let lm_bind = case meth_bind of
               FunBind {} -> meth_bind { fun_id = L (noAnnSrcSpan bndr_loc)
                                                    (idName local_meth_id) }
               _          -> pprPanic "tcMethodBody" (ppr meth_bind)
                       -- Substitute the local_meth_name for the binder
                       -- NB: the binding is always a FunBind, matched so
                       -- the update is total (an error otherwise)
NEW

p = 'compiler/GHC/Types/Id/Info.hs'
rep p, "          safe_occ = occ { occ_tail = NoTailCallInfo }\n", "          safe_occ = zapOccTailCallInfo occ\n"

# ---- haddock and Hadrian --------------------------------------------------------------
p = 'utils/haddock/haddock-api/src/Haddock.hs'
rep p, <<-'OLD', <<-'NEW'
    -- Disable pattern match warnings because they can be very expensive to
    -- check, set optimization level to 0 for fastest compilation.
    let dynflags'' = unsetPatternMatchWarnings $ updOptLevel 0 dynflags'
OLD
    -- Set optimization level to 0 for fastest compilation. (The pattern
    -- match checker's work cannot be turned off in this compiler, a
    -- non-exhaustive match being an error.)
    let dynflags'' = updOptLevel 0 dynflags'
NEW
rep p, <<-'OLD', ''
unsetPatternMatchWarnings :: DynFlags -> DynFlags
unsetPatternMatchWarnings dflags =
  List.foldl' wopt_unset dflags pattern_match_warnings
  where
    pattern_match_warnings =
      [ Opt_WarnIncompletePatternsRecUpd
      ]

OLD
rep 'hadrian/src/Settings/Warnings.hs', <<-'OLD', <<-'NEW'
        , package ghc          ? pure [ "-Wcpp-undef"
                                      , "-Wincomplete-record-updates"
                                      ]
OLD
        , package ghc          ? pure [ "-Wcpp-undef" ]
NEW
puts 'compiler edited'
