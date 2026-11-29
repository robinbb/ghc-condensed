{-# LANGUAGE ViewPatterns, PatternSynonyms #-}

module T11977 where

import Data.Char (Char)
import Data.Function (($))

-- A pattern synonym for a /function/

pattern F :: b -> Char -> b
pattern F a <- (($ 'a') -> a)
