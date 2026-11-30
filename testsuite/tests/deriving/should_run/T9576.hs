{-# OPTIONS_GHC -fdefer-type-errors #-}

module Main where

import Control.Monad ((>>))

import Data.Bool (Bool(True))
import Text.Show (Show)
import System.IO (print)

data Foo = MkFoo
data Bar = MkBar Foo deriving Show

main = do { print True; print (MkBar MkFoo) }

