module KeepCafs2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import KeepCafsBase

foreign export ccall "getX"
  getX :: IO Int

getX :: IO Int
getX = return (x + 1)
