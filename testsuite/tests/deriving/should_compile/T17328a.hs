module T17328a where

import Data.Bool (Bool(False))
import Data.Function (const)
import Data.Eq (Eq((==)))

newtype N1 = MkN1 N2

newtype N2 = MkN2 N1

instance Eq N2 where
  (==) = const (const False)
