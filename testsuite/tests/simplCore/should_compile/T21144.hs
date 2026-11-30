module T21144 where

import Prelude (fromInteger)

import Prelude (Double, Floating((**)), RealFloat(floatDigits),
                fromIntegral, type (~))

peps :: a ~ Double => a
peps = x where x = fromIntegral (floatDigits x) ** 2
