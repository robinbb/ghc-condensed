{-# LANGUAGE PatternSynonyms #-}

module RecompCompleteFixityA where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Define an infix pattern synonym
pattern (:!) :: a -> [a] -> [a]
pattern x :! xs = x : xs

