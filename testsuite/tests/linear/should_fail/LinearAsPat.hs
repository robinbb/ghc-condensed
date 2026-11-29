{-# LANGUAGE LinearTypes #-}

module LinearAsPat where

import Prelude  -- prelude-imports: no dump; list the names by hand

shouldFail :: Bool %1 -> Bool
shouldFail x@True = x
