{-# LANGUAGE TemplateHaskell #-}
module TH_NestedSplicesFail5 where

import Prelude  -- prelude-imports: no dump; list the names by hand

g1 = [|  [|  'r'  |]  |]
