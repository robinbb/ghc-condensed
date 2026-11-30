{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude (fromInteger)

import Data.Bool (Bool(False))
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Num((+)))

data Foo = Foo { foo :: Int, biz :: Bool }
data Bar = Bar { foo :: Int }

main :: IO ()
main = print $
  $$( [|| \ ( Bar { foo } ) -> foo ||] ) ( Bar 3 )
  + case $$( [|| \ r -> r { foo = 2, biz = False } ||] ) ( Foo 1 False ) of
      Foo { foo } -> foo

