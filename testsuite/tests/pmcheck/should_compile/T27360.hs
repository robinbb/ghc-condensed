module T27360 where

import Data.Bool (otherwise)

import GHC.Exts

f :: ()
f | False, considerAccessible = ()
  | otherwise = ()

g :: ()
g | False, True <- considerAccessible = ()
  | otherwise = ()
