module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foo
import System.Exit
import Control.Monad

main :: IO ()
main | fooTest [] = do
        replicateM_ 5 $ putStrLn "The quick brown fox jumps over the lazy dog"
        exitSuccess
     | otherwise = exitFailure
