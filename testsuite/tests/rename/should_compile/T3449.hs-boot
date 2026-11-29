
module T3449 (Foo, f1) where

import Data.Int (Int)

class Foo a where
    f1 :: a
    f2 :: a

unused :: Int

