{-# LANGUAGE OverloadedLists #-}

import Control.Monad (Monad(return))
data Foo = Foo

test :: Foo
test = [7]

main = return ()