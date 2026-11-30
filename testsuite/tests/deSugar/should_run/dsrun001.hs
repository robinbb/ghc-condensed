{-      Check that list comprehensions can be written
        in do-notation. This actually broke 2.02, with
        a pattern match failure in dsListComp!
-}

module Main where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Control.Monad (Monad(return))
import Text.Show (Show(show))
import System.IO (putStrLn)

main = putStrLn (show theList)
theList = do x <- [1..3]
             y <- [1..3]
             return (x,y)

