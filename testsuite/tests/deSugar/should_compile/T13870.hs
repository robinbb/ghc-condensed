-- !!! T13870 -- fields left out of a record construction, an error

module ShouldCompile where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Int (Int)

import Data.Functor.Identity

test1 :: Maybe Int
test1 = Just{}

test2 :: Maybe Int
test2 = Nothing{}

test3 :: Identity Int
test3 = Identity{}
