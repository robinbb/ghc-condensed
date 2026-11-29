
{-# OPTIONS_GHC -XGeneralizedNewtypeDeriving #-}

module Foo where

import Data.Int (Int)

class C a
instance C Int

newtype Foo = Foo Int
    deriving C

