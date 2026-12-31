module ShouldSucceed where

import Prelude

(al, am) = case [y+1 | (y,_) <- [(1,2)]] of { al':am' -> (al', am'); _ -> error "al: unexpected value" }
