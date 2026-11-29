module BadError where

import Data.Bool (Bool)
import Data.Int (Int)

import GHC.TypeLits
import Data.Proxy

f :: Proxy (a :: Symbol) -> Int
f _ = f (Proxy :: Proxy (Int -> Bool))
