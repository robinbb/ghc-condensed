{-# LANGUAGE LinearTypes #-}
{-# LANGUAGE OverloadedLists #-}

module LinearSequenceExpr where

import GHC.IsList (fromList, fromListN, toList)

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Char %1 -> Char %1 -> [Char]
f x y = [x .. y]
-- This ought to fail, because `fromList` in base, is unrestricted
