-- !!! Type re-exportation test
-- (from bug reported by Ross Paterson.)
module Mod114 (Stuff) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Mod114_Help hiding(Stuff(..))
