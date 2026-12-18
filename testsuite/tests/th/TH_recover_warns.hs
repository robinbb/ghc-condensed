{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -Wall #-}
module Bug where

import System.IO (IO, putStrLn)

import Prelude (fromInteger)
import Data.Bits (bitSize)
import Data.Int (Int)
import Data.List ((++))
import Text.Show (show)
import Language.Haskell.TH

-- Warnings should be preserved through recover
main :: IO ()
main = putStrLn $(recover (stringE "splice failed")
                          [| let x = "a" in show (bitSize (0 :: Int)) ++ x |])
