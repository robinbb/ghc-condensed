{-# LANGUAGE PatternGuards #-}

module T3078 where

import Prelude

data T = A Int | B Int

funny :: T -> Int
funny t = n
    where
      n | A x <- t = x
        | B x <- t = x
