{-# LANGUAGE TemplateHaskell #-}
module TH_NestedSplicesFail7 where

import Prelude  -- prelude-imports: no dump; list the names by hand

g3 = [|  [|| 'b' ||]  |]
