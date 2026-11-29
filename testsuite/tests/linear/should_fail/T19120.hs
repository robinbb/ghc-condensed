{-# LANGUAGE LinearTypes #-}
module T19120 where

import Prelude  -- prelude-imports: no dump; list the names by hand

notL :: Bool %1 -> Bool
notL True = False
notL False = True

z :: Bool %1 -> Bool
z x | notL x = True
z x | otherwise = notL x
