{-# language TemplateHaskell #-}
module C where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Char (toUpper)

import A.Sig
import B

veryExclaimA :: A -> String
veryExclaimA = fmap toUpper . exclaimA
