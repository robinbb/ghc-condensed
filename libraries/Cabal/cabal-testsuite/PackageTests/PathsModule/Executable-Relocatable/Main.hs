module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Paths_PathsModule (getBinDir)

main :: IO ()
main = do
    _ <- getBinDir
    return ()
