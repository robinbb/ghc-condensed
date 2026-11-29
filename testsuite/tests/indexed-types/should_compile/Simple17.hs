{-# LANGUAGE TypeFamilies #-}
module Simple17 where

import Data.Int (Int)
import Prelude (type (~))

foo :: Int -> Int
foo n = bar n
  where
    bar :: t ~ Int => Int -> t
    bar n = n

