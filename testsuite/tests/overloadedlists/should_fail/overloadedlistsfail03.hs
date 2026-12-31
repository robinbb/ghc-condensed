{-# LANGUAGE OverloadedLists #-}

import Prelude
import GHC.IsList (fromList, fromListN, toList)
main = print (length (['a',"b"] :: [Char]))
