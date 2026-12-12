-- !!! Checking the exhaustiveness of constructor
-- !!! with labelled fields.
module ShouldCompile where

import Data.Bool (Bool(False, True))
import Prelude (undefined)
import Prelude (error)

data E = B { a,b,c,d,e,f :: Bool }

bug x =
 case x of
  B _ _ _ _ True False    -> undefined
  B {e=True, f=False}     -> undefined
  B {a=_a,f=False,e=False} -> undefined
  _ -> error "bug: unexpected value"
