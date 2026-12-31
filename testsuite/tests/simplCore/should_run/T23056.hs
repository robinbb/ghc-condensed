module Main where

import Prelude

fun :: IO ()
fun = pure ()
{-# noinline fun #-}

{-# rules "fun" fun = putStrLn "fun" #-}

main :: IO ()
main = fun
