{-# LANGUAGE QuasiQuotes #-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Expr

main :: IO ()
main = do  case [expr|1 + 2|] of
             [expr|$x + $x|] -> print x
             _               -> return ()
