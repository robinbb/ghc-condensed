{-# LANGUAGE TypeOperators #-}

module T5948 where

import Prelude

type Foo = (Int ': '[])

type Bar = Int ': '[]
