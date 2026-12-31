{-# LANGUAGE OverloadedLists #-}

import Prelude
import GHC.IsList (fromList, fromListN, toList)
data Foo = Foo

test :: Foo
test = [7]

main = return ()