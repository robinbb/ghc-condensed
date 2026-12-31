{-# LANGUAGE Strict, GHC2021 #-}
module Main where

import Prelude

main = let !() = case not False of { False -> (); _ -> error "main: unexpected value" }
       in return ()
