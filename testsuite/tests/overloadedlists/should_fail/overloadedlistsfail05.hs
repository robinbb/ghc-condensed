{-# LANGUAGE OverloadedLists #-}

import Prelude
import GHC.IsList (fromList, fromListN, toList)
main = print (length (['a'..(10 :: Int)] :: [Int]))
