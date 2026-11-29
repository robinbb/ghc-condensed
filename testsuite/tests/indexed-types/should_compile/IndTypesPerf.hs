{-# LANGUAGE Haskell2010 #-}

-- This used lots of memory, and took a long time to compile, with GHC 6.12:
-- http://www.haskell.org/pipermail/glasgow-haskell-users/2010-May/018835.html

{-# LANGUAGE TypeFamilies #-}

module IndTypesPerf where

import Data.Function (($))
import Data.Int (Int)

import IndTypesPerfMerge

data Rec1 = Rec1 !Int

mkRec1 v = mk $ merge v () where mk (Tagged i :* ()) = Rec1 i
