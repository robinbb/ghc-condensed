{-# LANGUAGE PartialTypeSignatures #-}

module InstanceGivenOverlap3 where

import Data.Eq (Eq)

f :: Eq [a] => a -> _
f x = x
