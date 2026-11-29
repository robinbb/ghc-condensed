{-# LANGUAGE PartialTypeSignatures #-}
module Forall1 where

import Data.Bool (Bool(True))
import Data.Char (Char)

fall :: forall a. _ -> a
fall v = v

-- The wildcard should unify with a
test :: Char
test = fall True
