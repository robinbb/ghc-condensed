{-# LANGUAGE QuasiQuotes #-}
module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

main :: IO ()
main = p undefined
  where
    p = \parse -> case () of
                    [parse||] -> return ()
                    _ -> return ()
