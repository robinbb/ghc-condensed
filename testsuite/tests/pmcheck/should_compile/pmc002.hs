
module PMC002 where

import Prelude

f :: [a] -> Bool
f []              = True
f x  | (_:_) <- x = False -- exhaustive
