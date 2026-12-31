module M where

import Prelude

-- There should be a cost center in the -ddump-simpl output
addStuff x y = do
    x + y :: Int
