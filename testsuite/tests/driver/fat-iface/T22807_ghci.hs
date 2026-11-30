module T22807_ghci where


import Prelude (fromInteger)

import Data.Maybe (Maybe(Just))
import Data.Either (Either(Left, Right))

foo b =
    let x = Just [1..1000]
    in if b
        then Left x
        else Right x
