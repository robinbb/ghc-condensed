module Test (R(..)) where  

import Data.Char (Char)
import Data.Int (Int)
import Prelude (Float)

data R = R { x :: Char, y :: Int, z :: Float }
       | S { x :: Char }
       | T { y :: Int, z:: Float }
       | W

