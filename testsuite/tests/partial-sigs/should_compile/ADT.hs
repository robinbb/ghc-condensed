{-# LANGUAGE PartialTypeSignatures #-}
module ADT where

import Data.Bool (Bool(True))
import Data.Int (Int)

data Foo x y z = Foo x y z

bar :: Int -> _ Int
bar x = Foo True () x
