module T20185a where

import Prelude (fromInteger)

import Data.Int (Int)

data X = X { foo :: Y   }
data Y = Y { bar :: Int }

y :: Y
y = Y 1

x :: X
x = X y
