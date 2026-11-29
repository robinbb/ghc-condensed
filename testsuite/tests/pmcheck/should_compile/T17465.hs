module Lib where

import Data.Bool (Bool(False), otherwise)

f :: () -> ()
f _
  | False = ()
  | otherwise = ()

g :: () -> ()
g ()
  | False = ()
  | False = ()
  | otherwise = ()

h :: () -> ()
h x
  | () <- x, False = ()
  | False          = ()
  | otherwise      = ()
