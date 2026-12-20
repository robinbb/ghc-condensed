module Main (main) where

import Control.Monad (Monad((>>), (>>=)),
                      mapM_)
import System.IO (IO)

import System.Directory (getCurrentDirectory)
import System.Environment (getArgs, getEnv)
import System.IO (openFile, hClose, hPutStrLn, IOMode(..))

main :: IO ()
main = do
  args <- getArgs
  output_file <- getEnv "HIE_BIOS_OUTPUT"
  h <- openFile output_file AppendMode
  getCurrentDirectory >>= hPutStrLn h
  mapM_ (hPutStrLn h) args
  hClose h
