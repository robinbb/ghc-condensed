{-# LANGUAGE TemplateHaskell #-}
module Foo where

import Data.Int (Int)
import Prelude (
                Num(fromInteger))

import Bar

-- | some documentation
foo :: Int
foo = $(bar)
