{-# LANGUAGE PartialTypeSignatures #-}
module ExpressionSig where

import Prelude

bar :: Bool -> Bool
bar x = (x :: _)
