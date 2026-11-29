{-# LANGUAGE TemplateHaskell #-}
module TH_NestedSplicesFail8 where

import Prelude  -- prelude-imports: no dump; list the names by hand

g4 = [|| [|  'a'  |] ||]
