{-# OPTIONS_GHC -fforce-recomp #-}
{-# LANGUAGE PatternSynonyms #-}

module Lib where

import Data.String (String)

type List = []

pattern DefinitelyAString :: String -> String
pattern DefinitelyAString x = x

f :: String -> String
f (DefinitelyAString x) = x
