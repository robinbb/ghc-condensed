module Main (main) where

import Control.Monad (fail)

import Control.Monad (Monad((>>=)))
import System.IO (IO)

import System.Environment (getArgs)
import qualified Data.ByteString.Lazy as L

main :: IO ()
main = do
    (file : _) <- getArgs
    L.readFile file >>= L.putStr
