{-# LANGUAGE TypeData #-}
module Main where

import Control.Monad (Monad(return))
import Data.Int (Int)

type data T a where
  A :: T Int
  B :: T a

main = return ()
