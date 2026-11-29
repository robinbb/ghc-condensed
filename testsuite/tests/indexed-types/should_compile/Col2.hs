{-# LANGUAGE TypeFamilies #-}

module Col  where

import Data.List (filter, length)
import Data.Function ((.))
import Data.Eq (Eq((==)))
import Data.Int (Int)

type family Elem c

type instance Elem [e] = e

class (Eq (Elem c)) => Col c where
  count     :: Elem c -> c -> Int

instance Eq e => Col [e] where
  count     x = length . filter (==x)
