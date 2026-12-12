
module ExprSig where

import Data.Int (Int)
import Prelude (error, undefined)

f :: [forall a. a->a] -> Int
f _ = error "urk"

g1 = f undefined

-- This should be accepted (and wasn't)
g2 = f (undefined :: forall b. b)

f3 :: [forall a. a->a] -> b
f3 _ = error "urk"

g3 = f3 (undefined :: forall b. b)

