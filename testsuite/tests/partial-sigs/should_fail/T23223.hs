{-# LANGUAGE PartialTypeSignatures #-}
module Foo where

import Prelude

f :: (Show a) => a -> _ -> Bool
f x _y = x>x
