module TH_raiseErr1 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Language.Haskell.TH

foo = $(do { report True "Error test succeeded"; fail "" })
