{-# LANGUAGE TypeApplications #-}

module T13986 where

import Prelude (fromInteger)
import Prelude (error)

import Data.Bool (Bool(True))

foo x₁@True = 10
foo _ = error "foo: unexpected argument"
