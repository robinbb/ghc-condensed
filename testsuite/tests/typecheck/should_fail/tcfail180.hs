
-- Showed up a bug in bodySplitTyConApp

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

p :: f b
p = error "urk"

g _ = case p of
        True -> ()
