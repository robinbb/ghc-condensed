-- Tests readings of record syntax

module Main where

import Data.Maybe (Maybe)
import Data.Int (Int)
import Text.Read (Read, read)
import Text.Show (Show)
import System.IO (print)

data Foo = Foo { x :: Baz, y :: Maybe Int } deriving (Read,Show)

infix 0 :%%
data Baz = Int :%% Int deriving( Read,Show)


main = print (read "Foo { x = 1 :%% 2, y = Just 4 }" :: Foo)
