module Main where

import Control.Applicative (Applicative(pure))
import System.IO (IO, putStrLn)

fun :: IO ()
fun = pure ()
{-# noinline fun #-}

{-# rules "fun" fun = putStrLn "fun" #-}

main :: IO ()
main = fun
