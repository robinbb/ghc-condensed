module T21144 where

import Prelude

peps :: a ~ Double => a
peps = x where x = fromIntegral (floatDigits x) ** 2
