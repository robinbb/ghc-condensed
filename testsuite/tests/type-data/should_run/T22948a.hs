{-# LANGUAGE TypeData #-}
module Main where

import Prelude

type data T a where
  A :: T Int
  B :: T a

main = return ()
