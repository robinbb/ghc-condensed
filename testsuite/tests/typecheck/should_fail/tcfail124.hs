
module ShouldFail where

import Data.Bool (Bool)
import Data.Eq (Eq)
import Prelude (error)

-- With the new typechecker (GHC 7.1), these now all pass

f1 :: (forall a. Eq a => [a]) -> Bool
f1 xs@(x:_)  = x
f1 _ = error "f1: unexpected argument"

f2 :: (forall a. Eq a => [a]) -> Bool
f2 [x] = x
f2 _ = error "f2: unexpected argument"

f3 :: (forall a. Eq a => [a]) -> Bool
f3 (x:[]) = x
f3 _ = error "f3: unexpected argument"
