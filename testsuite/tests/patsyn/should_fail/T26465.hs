{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module T26465 where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Eq (Eq)

f :: Eq a => a -> Maybe a
f _ = Nothing

-- Monomorphism restriction bites
-- Eq a[tau:0] => a[tau:0] -> Maybe a[tau:0]
g = f

pattern P x <- ( g -> Just x )
