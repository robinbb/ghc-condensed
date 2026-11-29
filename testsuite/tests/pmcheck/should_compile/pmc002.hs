{-# OPTIONS_GHC -fwarn-incomplete-patterns -fwarn-overlapping-patterns #-}

module PMC002 where

import Data.Bool (Bool(False, True))

f :: [a] -> Bool
f []              = True
f x  | (_:_) <- x = False -- exhaustive
