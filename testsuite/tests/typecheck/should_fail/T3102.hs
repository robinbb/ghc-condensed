module Bug where

import Prelude (fromInteger)

import Data.Int (Int)
import Data.String (String)
import GHC.Stack (HasCallStack)

t :: forall a. (HasCallStack => a) -> String
t _ = "Hello"

f :: (forall a. a -> String) -> Int
f _ = 3

result :: Int
result = f (\x -> t x)
  -- Simple subsumption (#17775) requires eta expansion here

-- This should work.
-- Elaborated result = f (/\a. \x:a. t @a (\p::Int. x))
-- But it did not work in 8.0.1; fixed in HEAD
