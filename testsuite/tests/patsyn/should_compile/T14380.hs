{-# LANGUAGE OverloadedLists #-}
{-# LANGUAGE PatternSynonyms #-}

module T14380 where

import Data.Int (Int)

data Foo = Foo [Int]
pattern Bar :: Foo
pattern Bar = Foo []
