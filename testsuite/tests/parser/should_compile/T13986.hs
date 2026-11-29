{-# LANGUAGE TypeApplications #-}

module T13986 where

import Data.Bool (Bool(True))

foo x₁@True = 10
