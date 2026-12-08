{-# LANGUAGE Strict, GHC2021 #-}
module Main where

import Data.Bool (Bool(False), not)
import Control.Monad (Monad(return))
import Prelude (error)

main = let !() = case not False of { False -> (); _ -> error "main: unexpected value" }
       in return ()
