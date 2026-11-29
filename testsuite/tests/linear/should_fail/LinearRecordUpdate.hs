{-# LANGUAGE LinearTypes #-}

module LinearRecordUpdate where

import Prelude  -- prelude-imports: no dump; list the names by hand

data R = R { x :: Int, y :: Bool }

shouldFail :: R %1 -> R
shouldFail r = r { y = False }
