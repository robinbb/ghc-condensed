{-# LANGUAGE QuasiQuotes #-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

parse = undefined

main :: IO ()
main = case () of
         [parse||] -> return ()
         _ -> return ()
