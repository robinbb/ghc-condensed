{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE UnboxedSums #-}
module Main where

import Data.Char (Char)
import Data.Function ((.))
import Control.Monad (Monad(return, (>>=)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import Language.Haskell.TH

data T = T (# Int | Char #)

$(return [])

main :: IO ()
main = putStrLn $(reify ''T >>= stringE . show)
