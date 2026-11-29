{-# LANGUAGE PatternSynonyms #-}
module ShouldFail where

import Data.Maybe (Maybe(Just))

-- This is now ok (following GHC proposal #94)
pattern P x y <- x@(Just y)
