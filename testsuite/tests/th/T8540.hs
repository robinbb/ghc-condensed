{-# LANGUAGE TemplateHaskell #-}
module T8540 where

import Data.Int (Int)

import T8540a

baz :: Int
baz = $foo
