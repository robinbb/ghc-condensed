module PartialTypeSignaturesEnabled where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- The PartialTypeSignatures extension should be enabled
foo :: _ -> _
foo x = not x
