module T13157 where

import Data.Bool (Bool(False, True), not)
import Data.Function (id)
import Prelude (seq)

f g x = (case g x of True  -> not
                     False -> id) `seq` True
