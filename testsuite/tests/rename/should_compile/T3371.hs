{-# LANGUAGE RecordWildCards #-}
-- Should report the unused 'a' (an error), but not the unused 'c'

module T3371(bar) where

import Prelude

data Foo = Foo { a,b,c :: Int } deriving(Eq)

bar Foo{ a = a, ..} = print b
