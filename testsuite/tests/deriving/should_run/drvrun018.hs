
-- Test Show on unboxed types

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.Int (Int)
import Text.Read (Read, read)
import Text.Show (Show)
import System.IO (print)

data Foo = Int `MkFoo` Int deriving( Read, Show )

main = do { print (MkFoo 4 5)
          ; print (read "3 `MkFoo` 5" :: Foo) }
