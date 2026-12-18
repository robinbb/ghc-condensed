{-# LANGUAGE CPP #-}

module Set (
   Set, null, member, empty, singleton,
   union, difference, filter, fold,
   fromList, toAscList
) where

import Prelude hiding ( null, filter )
import Data.Set

