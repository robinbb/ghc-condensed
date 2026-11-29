{-# LANGUAGE TemplateHaskell #-}
module TH_NestedSplicesFail3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f3 x = $$( [| 'x' |] )
