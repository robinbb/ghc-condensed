module Main where

import Data.Bool (Bool(True))
import Data.Function (id)
import System.IO (print)

newtype T a = MkT a

-- #9128: we treated x as absent!!!!

f x = let {-# NOINLINE h #-}
          h = case x of MkT g -> g
      in 
      h (h (h (h (h (h True)))))

main = print (f (MkT id))
