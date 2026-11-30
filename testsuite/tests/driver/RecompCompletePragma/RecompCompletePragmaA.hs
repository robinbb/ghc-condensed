{-# LANGUAGE PatternSynonyms #-}
module RecompCompletePragmaA where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Int (Int)
import Data.String (String)

-- Define a pattern synonym
pattern P :: Int
pattern P = 42

pattern Q :: Bool
pattern Q = True

pattern Z :: String
pattern Z = ""
