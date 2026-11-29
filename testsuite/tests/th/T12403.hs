{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE UnboxedTuples #-}
module Main where

import Data.Function ((.))
import Control.Monad (Monad(return, (>>=)))
import Data.Int (Int)
import System.IO (IO, putStrLn)

import Language.Haskell.TH

data T = T (# Int, Int #)

$(return [])

main :: IO ()
main = putStrLn $(reify ''T >>= stringE . pprint)
