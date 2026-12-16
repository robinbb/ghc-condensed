#!/usr/bin/env ruby
# frozen_string_literal: true
# The pattern-match predicates lose their DynFlags argument (nothing in
# them reads a flag now), and matchWrapper its then-unused dflags binding.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
def rep(path, old, new)
  s = File.read(path)
  n = s.scan(old).size
  abort "#{path}: #{n} matches for #{old[0, 60].inspect}" unless n == 1
  File.write(path, s.sub(old) { new })
end
p = 'compiler/GHC/HsToCore/Pmc/Utils.hs'
rep p, "isMatchContextPmChecked :: DynFlags -> Origin -> HsMatchContext fn -> Bool\nisMatchContextPmChecked dflags origin ctxt\n  =  requiresPMC origin\n  && (overlapping ctxt || exhaustive dflags ctxt)\n",
       "isMatchContextPmChecked :: Origin -> HsMatchContext fn -> Bool\nisMatchContextPmChecked origin ctxt\n  =  requiresPMC origin\n  && (overlapping ctxt || exhaustive ctxt)\n"
rep p, "isMatchContextPmChecked_SinglePat :: DynFlags -> Origin -> HsMatchContext fn -> LPat GhcTc -> Bool\nisMatchContextPmChecked_SinglePat dflags origin ctxt pat\n",
       "isMatchContextPmChecked_SinglePat :: Origin -> HsMatchContext fn -> LPat GhcTc -> Bool\nisMatchContextPmChecked_SinglePat origin ctxt pat\n"
rep p, "  | otherwise\n  = overlapping ctxt || exhaustive dflags ctxt\n", "  | otherwise\n  = overlapping ctxt || exhaustive ctxt\n"
p = 'compiler/GHC/HsToCore/Match.hs'
rep p, "  = do  { dflags <- getDynFlags\n        ; locn   <- getSrcSpanDs\n        ; new_vars    <- case matches of\n",
       "  = do  { locn   <- getSrcSpanDs\n        ; new_vars    <- case matches of\n"
rep p, "ppr (isMatchContextPmChecked dflags origin ctxt)])", "ppr (isMatchContextPmChecked origin ctxt)])"
rep p, "            if isMatchContextPmChecked dflags origin ctxt\n", "            if isMatchContextPmChecked origin ctxt\n"
rep p, "         if  isMatchContextPmChecked_SinglePat dflags FromSource ctx pat\n", "         if  isMatchContextPmChecked_SinglePat FromSource ctx pat\n"
puts 'predicates edited'
