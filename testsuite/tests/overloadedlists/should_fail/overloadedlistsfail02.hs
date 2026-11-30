{-# LANGUAGE OverloadedLists #-}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.IsList (fromList, fromListN, toList)
import Prelude (fromInteger, fromRational, negate)
import Control.Monad (Monad(return))
data Foo = Foo

test :: Foo
test = [7]

main = return ()