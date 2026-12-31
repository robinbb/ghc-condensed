module T27360 where

import Prelude

import GHC.Exts

f :: ()
f | False, considerAccessible = ()
  | otherwise = ()

g :: ()
g | False, True <- considerAccessible = ()
  | otherwise = ()
