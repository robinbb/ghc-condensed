{-# LANGUAGE PartialTypeSignatures #-}

module InstanceGivenOverlap3 where

import Prelude

f :: Eq [a] => a -> _
f x = x
