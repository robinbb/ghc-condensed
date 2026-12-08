module T5455 where

import Data.String (String)

-- We should get just one error message here (the pattern binding)

w2 :: String -> String
w2 x2 = let (a:as) = x2 in (a:a:as)
