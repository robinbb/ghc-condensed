module Main (main) where

import Control.Monad ((>>=))
import Prelude (fromInteger, maybe, error)

import Data.List (length, lines, replicate, unlines)
import Data.Char (Char)
import Data.Function (($), (.))
import Control.Monad (mapM_)
import Data.Int (Int)
import Data.String (String)
import Text.Read (read)
import System.IO (IO, print)
import Prelude (Num((+)))

import System.Environment (getArgs)
import qualified Data.List.NonEmpty as NE

mkText :: Int -> Int -> Char -> String
mkText ll ln c =
    unlines $ [replicate k c | k <- [ll .. ll+ln]]

main :: IO ()
main = do
    args <- getArgs
    let (ll, ln, c) =
          case args of
            (a1:a2:a3:_) -> (read a1, read a2, maybe (error "head: empty list") NE.head (NE.nonEmpty a3))
            (a1:a2:_)    -> (read a1, read a2, 'a')
            (a1:_)       -> (read a1, 3, 'b')
            _            -> (100000, 5, 'c')
    mapM_ (print . length) (lines $ mkText ll ln c)
