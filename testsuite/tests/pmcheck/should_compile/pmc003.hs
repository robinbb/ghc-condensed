{-# OPTIONS_GHC -fwarn-incomplete-patterns -fwarn-overlapping-patterns #-}

module PMC003 where

import Data.Bool (Bool(False, True))

f :: Bool -> Bool -> ()
f _    False = ()
f True False = ()
f _    _     = ()

