{-# LANGUAGE TemplateHaskellQuotes #-}
module TTH_top_splice where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Should be a compile time error as TemplateHaskell is not enabled.

qux = $$([|| 1 ||])


