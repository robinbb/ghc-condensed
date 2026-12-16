#!/usr/bin/env ruby
# frozen_string_literal: true
# Exact-string edits for the incomplete-record-selectors removal:
# compiler, Hadrian. Each old text must occur exactly once.
R = File.expand_path('..', __dir__)
def edit(path, pairs)
  full = File.join(R, path)
  text = File.read(full)
  pairs.each do |old, new|
    n = text.scan(old).size
    abort "#{path}: #{n} matches for #{old.inspect[0, 70]}" unless n == 1
    text = text.sub(old, new)
  end
  File.write(full, text)
  puts "edited #{path} (#{pairs.size})"
end

edit('compiler/GHC/Driver/Flags.hs', [
  ["   | Opt_WarnIncompleteRecordSelectors               -- ^ @since 9.10\n", ''],
  ["  Opt_WarnIncompleteRecordSelectors               -> \"incomplete-record-selectors\" :| []\n", ''],
  ["        Opt_WarnIncompleteRecordSelectors,\n", '']
])
edit('compiler/GHC/Driver/Session.hs', [
  ["  Opt_WarnIncompleteRecordSelectors -> warnSpec x\n", '']
])
edit('compiler/GHC/HsToCore/Errors/Ppr.hs', [
  ['    DsIncompleteRecordSelector{}                -> WarningWithFlag Opt_WarnIncompleteRecordSelectors',
   '    DsIncompleteRecordSelector{}                -> ErrorWithoutFlag']
])
edit('compiler/GHC/Tc/Errors/Ppr.hs', [
  ["    TcRnHasFieldResolvedIncomplete{}\n      -> WarningWithFlag Opt_WarnIncompleteRecordSelectors",
   "    TcRnHasFieldResolvedIncomplete{}\n      -> ErrorWithoutFlag"]
])
edit('compiler/GHC/HsToCore/Errors/Types.hs', [
  ["  {-| DsIncompleteRecordSelector is a warning triggered when we are not certain whether\n" \
   "      a record selector application will be successful. Currently, this means that\n" \
   "      the warning is triggered when there is a record selector of a data type that\n" \
   "      does not have that field in all its constructors.\n",
   "  {-| DsIncompleteRecordSelector is an error (no flag) reported when we are not\n" \
   "      certain whether a record selector application will be successful: the\n" \
   "      selector's data type does not have that field in all its constructors,\n" \
   "      and the pattern-match checker cannot rule those constructors out at the\n" \
   "      application. GHC reported it as a warning under\n" \
   "      -Wincomplete-record-selectors, a flag this compiler lacks.\n"]
])
edit('compiler/GHC/Tc/Errors/Types.hs', [
  ["  {-| TcRnHasFieldResolvedIncomplete is a warning triggered when a HasField constraint\n" \
   "      is resolved for a record field for which a `getField @\"field\"` application\n" \
   "      might not be successful. Currently, this means that the warning is triggered when\n" \
   "      the parent data type of that record field does not have that field in all\n" \
   "      its constructors.\n",
   "  {-| TcRnHasFieldResolvedIncomplete is an error (no flag) reported when a HasField\n" \
   "      constraint is resolved for a record field for which a `getField @\"field\"`\n" \
   "      application might not be successful: the parent data type of that record\n" \
   "      field does not have that field in all its constructors. GHC reported it\n" \
   "      as a warning under -Wincomplete-record-selectors, a flag this compiler\n" \
   "      lacks.\n"]
])
edit('compiler/GHC/HsToCore/Pmc.hs', [
  ["As such, it makes sense to warn about such potential crashes.\n" \
   "We do so whenever -Wincomplete-record-selectors is present, and we utilise\n" \
   "the pattern-match coverage checker for precise results, because there are many\n" \
   "uses of selectors for partial fields which are in fact dynamically safe.\n" \
   "\n" \
   "Pmc can detect two very common safe uses for which we will not warn:\n",
   "As such, such a potential crash is an error in this compiler, with no flag\n" \
   "(GHC reported it as a warning under -Wincomplete-record-selectors, a flag\n" \
   "this compiler lacks), and we utilise the pattern-match coverage checker for\n" \
   "precise results, because there are many uses of selectors for partial fields\n" \
   "which are in fact dynamically safe.\n" \
   "\n" \
   "Pmc can detect two very common safe uses for which we will not report:\n"],
  ["We generate warnings for incomplete record selectors in two places:\n",
   "We report incomplete record selectors in two places:\n"],
  ["       ; when inhabited $ warn_incomplete arg_id uncov_nablas }\n",
   "       ; when inhabited $ report_incomplete arg_id uncov_nablas }\n"],
  ["     warn_incomplete arg_id uncov_nablas = do\n",
   "     report_incomplete arg_id uncov_nablas = do\n"]
])
edit('compiler/GHC/HsToCore/Expr.hs', [
  ["  = do { -- Record selectors are warned about if they are not present in all of the\n" \
   "         -- parent data type's constructors, or always in case of pattern synonym record\n" \
   "         -- selectors (regulated by a flag). However, this only produces a warning if\n" \
   "         -- it's not a part of a record selector application. For example:\n" \
   "         --         data T = T1 | T2 {s :: Bool}\n" \
   "         --         g y = map s y   -- Warn here\n" \
   "         --         f x = s x       -- No warning here\n",
   "  = do { -- A record selector that is not present in all of the parent data\n" \
   "         -- type's constructors is an error (no flag; GHC's\n" \
   "         -- -Wincomplete-record-selectors) unless the pattern-match checker\n" \
   "         -- proves the application safe; an unsaturated selector is always\n" \
   "         -- reported. For example:\n" \
   "         --         data T = T1 | T2 {s :: Bool}\n" \
   "         --         g y = map s y   -- Reported here\n" \
   "         --         f x = s x       -- Reported here too: x may be T1\n" \
   "         --         h T1 = False\n" \
   "         --         h x  = s x      -- Not reported: x is T2\n"]
])
edit('compiler/GHC/Tc/Instance/Class.hs', [
  ["                              -- Warn about incomplete record selection\n" \
   "                           ; warnIncompleteRecSel dflags sel_id loc }\n",
   "                              -- Report an incomplete record selection\n" \
   "                           ; checkIncompleteRecSel dflags sel_id loc }\n"],
  ["warnIncompleteRecSel :: DynFlags -> Id -> CtLoc -> TcM ()\n" \
   "-- Warn about incomplete record selectors\n" \
   "-- See (IRS6) in Note [Detecting incomplete record selectors] in GHC.HsToCore.Pmc\n" \
   "warnIncompleteRecSel dflags sel_id ct_loc\n",
   "checkIncompleteRecSel :: DynFlags -> Id -> CtLoc -> TcM ()\n" \
   "-- Report an incomplete record selector: an error with no flag\n" \
   "-- See (IRS6) in Note [Detecting incomplete record selectors] in GHC.HsToCore.Pmc\n" \
   "checkIncompleteRecSel dflags sel_id ct_loc\n"],
  ["  = addDiagnostic $\n    TcRnHasFieldResolvedIncomplete (idName sel_id) fallible_cons maxCons\n",
   "  = addErrTc $\n    TcRnHasFieldResolvedIncomplete (idName sel_id) fallible_cons maxCons\n"]
])
edit('compiler/GHC/Runtime/Heap/Inspect.hs', [
  ["#if __GLASGOW_HASKELL__ > 912\n" \
   "{-# OPTIONS_GHC -Wwarn=incomplete-record-selectors #-}\n" \
   "-- This module has a bunch of uses of incomplete record selectors\n" \
   "-- and it is FAR from obvious that they won't cause crashes.\n" \
   "-- But I don't want them to kill CI, so the above flag turns\n" \
   "-- them into warnings\n" \
   "#endif\n\n", '']
])
edit('compiler/GHC/Unit/Module/Deps.hs', [
  ["{-# OPTIONS_GHC -Wwarn=incomplete-record-selectors #-}\n\n", ''],
  ["import Data.Function (on)\n", ''],
  ["    usage2@UsagePackageModule {}\n    = (compare `on` usg_mod) usage1 usage2\n",
   "    usage2@UsagePackageModule {}\n    = compare (usg_mod usage1) (usg_mod usage2)\n"],
  ["    usage2@UsageHomeModule {}\n    = (compare `on` Module <$> usg_unit_id <*> usg_mod_name) usage1 usage2\n",
   "    usage2@UsageHomeModule {}\n" \
   "    = compare (Module (usg_unit_id usage1) (usg_mod_name usage1))\n" \
   "              (Module (usg_unit_id usage2) (usg_mod_name usage2))\n"],
  ["    = (lexicalCompareFS `on` usg_file_path) usage1 usage2\n",
   "    = lexicalCompareFS (usg_file_path usage1) (usg_file_path usage2)\n"],
  ["    = (lexicalCompareFS `on` usg_dir_path) usage1 usage2\n",
   "    = lexicalCompareFS (usg_dir_path usage1) (usg_dir_path usage2)\n"],
  ["    usage2@UsageHomeModuleBytecode {}\n    = (compare `on` Module <$> usg_unit_id <*> usg_mod_name) usage1 usage2\n",
   "    usage2@UsageHomeModuleBytecode {}\n" \
   "    = compare (Module (usg_unit_id usage1) (usg_mod_name usage1))\n" \
   "              (Module (usg_unit_id usage2) (usg_mod_name usage2))\n"],
  ["    usage2@UsageMergedRequirement {}\n    = (compare `on` usg_mod) usage1 usage2\n",
   "    usage2@UsageMergedRequirement {}\n    = compare (usg_mod usage1) (usg_mod usage2)\n"]
])
edit('hadrian/src/Settings/Warnings.hs', [
  ["        , package cabal        ? pure [ \"-Wno-deriving-typeable\", \"-Wno-incomplete-record-selectors\" ]\n" \
   "             -- The -Wno-incomplete-record-selectors is due to\n" \
   "             -- https://github.com/haskell/cabal/issues/10402\n" \
   "             -- If that ticket is fixed, bwe can remove the flag again\n",
   "        , package cabal        ? pure [ \"-Wno-deriving-typeable\" ]\n"]
])
