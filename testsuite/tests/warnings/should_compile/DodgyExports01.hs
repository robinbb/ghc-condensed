{-# OPTIONS_GHC -fwarn-dodgy-exports #-}
module Foo (T(..)) where

import Data.Int (Int)

type T = Int
