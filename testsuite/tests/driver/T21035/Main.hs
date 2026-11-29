{-# LANGUAGE TemplateHaskell #-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import HsDep (hsDep)
import M(f)

return hsDep

main = f
