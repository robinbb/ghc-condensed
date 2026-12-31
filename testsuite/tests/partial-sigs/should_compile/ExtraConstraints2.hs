{-# LANGUAGE PartialTypeSignatures #-}
module ExtraConstraints2 where

import Prelude

foo :: _ => String
foo = "x"

-- No extra constraints
