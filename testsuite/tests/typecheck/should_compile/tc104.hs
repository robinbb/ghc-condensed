-- !!! Checking that Main.main's type can now be of the form (IO a)
module Main(main) where

import Data.Function (id)
import Control.Monad (Monad(return, (>>)))
import System.IO (putStrLn)

main = putStrLn "Hello" >> return (id)
