{-# LANGUAGE OverloadedLists #-}

import Prelude
import GHC.IsList (fromList, fromListN, toList)
main = print (["a".."b"] :: [String])
