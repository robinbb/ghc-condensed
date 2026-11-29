{-# LANGUAGE PartialTypeSignatures #-}
module ExpressionSig where

import Data.Bool (Bool)

bar :: Bool -> Bool
bar x = (x :: _)
