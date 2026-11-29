{-# LANGUAGE PartialTypeSignatures #-}
{-# LANGUAGE GADTs #-}
module ExtraConstraints2 where

import Data.String (String)

foo :: _ => String
foo = "x"

-- No extra constraints
