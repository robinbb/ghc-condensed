{-# LANGUAGE StrictData #-}
{-# LANGUAGE TypeData #-}

module Main where

import Control.Applicative (Applicative(pure))
import System.IO (IO)

type data Nat = Zero | Succ Nat

main :: IO ()
main = pure ()
