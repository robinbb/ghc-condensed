{-# LANGUAGE TemplateHaskellQuotes #-}
module TH_double_splice where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Should be a compile time error as TemplateHaskell is not enabled.

foo = [| $($(error "should not happen")) |]

