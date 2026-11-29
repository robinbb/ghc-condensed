{-# LANGUAGE QuasiQuotes #-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import QQ

main = putStrLn [myq|hello|]
