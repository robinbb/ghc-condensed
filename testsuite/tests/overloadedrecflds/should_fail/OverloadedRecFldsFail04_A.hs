
module OverloadedRecFldsFail04_A (U(..), V(MkV, x), Unused(..), u) where

import Prelude

data U = MkU { x :: Bool, y :: Bool }
data V = MkV { x :: Int }
data Unused = MkUnused { unused :: Bool }

u = MkU False True
