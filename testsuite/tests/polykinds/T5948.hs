{-# LANGUAGE TypeOperators #-}

module T5948 where

import Data.Int (Int)

type Foo = (Int ': '[])

type Bar = Int ': '[]
