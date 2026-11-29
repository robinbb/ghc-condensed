{-# LANGUAGE GADTs #-}
module T15558 where

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (type (~))

data T a where
  MkT :: T Int

data Foo a = MkFoo ((a ~ Bool) => ())

f :: T a -> Foo a
f MkT = MkFoo ()

-- g :: Foo Int
-- g = f MkT
