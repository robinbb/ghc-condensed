{-# LANGUAGE TemplateHaskell #-}
module TH_NestedSplicesFail1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f1 x = [| $$x |]
