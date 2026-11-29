module T13311 where

import Data.Maybe (Maybe)
import Data.Monoid (Monoid(mempty))
import System.IO (IO, putChar)

f :: forall a. (Monoid a) => forall b. (Monoid b) => Maybe a -> Maybe b
f _ = mempty

g :: IO ()
g = do
  f
  putChar 'a'
