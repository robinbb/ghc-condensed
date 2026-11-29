module M where

import Data.Int (Int)
import Prelude (Num((+)))

-- There should be a cost center in the -ddump-simpl output
addStuff x y = do
    x + y :: Int
