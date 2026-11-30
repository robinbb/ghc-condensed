module Main where

import Control.Monad ((>>), (>>=))
import Prelude (fromInteger)

import Data.List (map, unlines)
import Data.Function (($), (.))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, print, putStr)

import System.Process

main :: IO ()
main = do
  let text = unlines . map show $ [1..10000 :: Int]
  (code, out, _) <- readProcessWithExitCode "head" ["-n", "1"] text
  print code
  putStr out
