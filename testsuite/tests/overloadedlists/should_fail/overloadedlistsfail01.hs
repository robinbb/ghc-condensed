{-# LANGUAGE OverloadedLists #-}

-- This will fail because there is no type defaulting implemented as of yet.

import Prelude
import GHC.IsList (fromList, fromListN, toList)
main = print [1]
