
module OverloadedRecFldsFail04_A (U(..), V(MkV, x), Unused(..), u) where

import Data.Bool (Bool(False, True))
import Data.Int (Int)

data U = MkU { x :: Bool, y :: Bool }
data V = MkV { x :: Int }
data Unused = MkUnused { unused :: Bool }

u = MkU False True
